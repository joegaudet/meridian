import Component from '@glimmer/component'
import { tracked } from '@glimmer/tracking'
import { fn } from '@ember/helper'
import { on } from '@ember/modifier'
import { htmlSafe } from '@ember/template'
import { buildWaiter } from '@ember/test-waiters'
import type { ImageryRelease, ImageryTimeline } from '@meridian-ts/core'
import { query, type MapApi } from '@meridian-ts/ember'
import { eq, PlaybackButtons, Switch } from './parts.gts'
import { formatDate, MapView, pick, releasesOf } from './releases.ts'

const waiter = buildWaiter('@meridian-ts/wayback:playback')

const SPEEDS = [1, 2, 4] as const

/** The time that playback shows each release at 1×, after its tiles load. */
const STEP_MS = 1000

const percent = (value: number) => htmlSafe(`left: ${value}%`)

export interface WaybackTimelineSignature {
  Element: HTMLDivElement
  Args: {
    /** The value that `<MeridianMap>` yields. */
    map: MapApi
    timeline: ImageryTimeline
    /** The id of the release on the map. Default: the newest release. */
    release?: string
    /** Each change of the control calls it. */
    onReleaseChange?: (id: string) => void
    /** `bar` (default): a slider for the full width. `compact`: a list of dates. */
    variant?: 'bar' | 'compact'
  }
}

/**
 * The timeline of the releases: step, play, and (with `changesAt`) "Changes here only". The
 * playback goes to the next release only after the map loads the tiles in view.
 */
export default class WaybackTimeline extends Component<WaybackTimelineSignature> {
  private list = releasesOf(this, () => this.args.timeline)
  private view = new MapView(this, this.args.map.instance)
  private changes = query(this, {
    args: () => {
      const { timeline } = this.args
      return timeline.changesAt ? ([timeline, this.view.center, this.view.zoom] as const) : undefined
    },
    run: ([timeline, at, zoom], signal) =>
      timeline.changesAt?.(at, zoom, { signal }) ?? Promise.resolve([]),
  })

  @tracked private only = false
  @tracked private playing = false
  @tracked private speed: number = 1
  private dragging = false
  private wake?: () => void

  private get compact() {
    return this.args.variant === 'compact'
  }

  private get hasChanges() {
    return Boolean(this.args.timeline.changesAt)
  }

  /** The releases, the oldest first: the order of the slider. */
  private get chrono(): ImageryRelease[] {
    return [...(this.list.value ?? [])].reverse()
  }

  private get current(): ImageryRelease | undefined {
    return pick(this.list.value ?? [], this.args.release)
  }

  private get index(): number {
    const id = this.current?.id
    return this.chrono.findIndex(release => release.id === id)
  }

  private get changed(): Set<string> {
    return new Set((this.changes.value ?? []).map(release => release.id))
  }

  private isChanged = (release: ImageryRelease) => this.changed.has(release.id)

  /** The indexes that the buttons, the keys and the playback go to. */
  private get stops(): number[] {
    const all = this.chrono.map((_, index) => index)
    if (!this.only || this.changed.size === 0) return all
    return all.filter(index => this.changed.has(this.chrono[index]!.id))
  }

  private get note(): string {
    const changed = this.changed
    if (changed.size === 0 || !this.current) return ''
    if (changed.has(this.current.id)) return 'The imagery changed here in this release.'
    const same = this.chrono
      .slice(0, this.index)
      .reverse()
      .find(release => changed.has(release.id))
    return same ? `Same imagery here as ${formatDate(same.date)}.` : ''
  }

  private go(index: number | undefined): boolean {
    const release = index === undefined ? undefined : this.chrono[index]
    if (!release || index === this.index) return false
    this.args.onReleaseChange?.(release.id)
    return true
  }

  /** Goes to the next stop in the direction. `false` when there is none. */
  private step(direction: 1 | -1): boolean {
    const index = this.index
    const stops = direction > 0 ? this.stops : [...this.stops].reverse()
    return this.go(stops.find(stop => (direction > 0 ? stop > index : stop < index)))
  }

  private previous = () => this.step(-1)
  private next = () => this.step(1)

  private toggleOnly = () => {
    this.only = !this.only
  }

  private setSpeed = (speed: number) => {
    this.speed = speed
  }

  private onKey = (event: KeyboardEvent) => {
    const stops = this.stops
    const moves: Record<string, () => unknown> = {
      ArrowLeft: this.previous,
      ArrowDown: this.previous,
      ArrowRight: this.next,
      ArrowUp: this.next,
      Home: () => this.go(stops[0]),
      End: () => this.go(stops.at(-1)),
    }
    const move = moves[event.key]
    if (!move) return
    event.preventDefault()
    move()
  }

  private pointAt(event: PointerEvent) {
    const track = event.currentTarget as HTMLElement
    const box = track.getBoundingClientRect()
    const ratio = Math.min(1, Math.max(0, (event.clientX - box.left) / (box.width || 1)))
    this.go(Math.round(ratio * (this.chrono.length - 1)))
  }

  private onPointerDown = (event: PointerEvent) => {
    this.dragging = true
    ;(event.currentTarget as HTMLElement).setPointerCapture?.(event.pointerId)
    this.pointAt(event)
  }

  private onPointerMove = (event: PointerEvent) => {
    if (this.dragging) this.pointAt(event)
  }

  // `pointercancel` too: the browser can take the pointer, for example for a scroll.
  private onPointerUp = () => {
    this.dragging = false
  }

  private onSelect = (event: Event) => {
    this.args.onReleaseChange?.((event.target as HTMLSelectElement).value)
  }

  private toggle = () => {
    if (this.playing) {
      this.stop()
      return
    }
    if (this.index === this.stops.at(-1)) this.go(this.stops[0])
    this.playing = true
    void this.play(++this.run)
  }

  // Each playback has a number. A stop or a new play ends the old one, also while it waits.
  private run = 0

  private stop() {
    this.run++
    this.playing = false
    this.wake?.()
  }

  private async play(run: number) {
    const token = waiter.beginAsync()
    const live = () => run === this.run && !this.isDestroying
    try {
      while (live()) {
        await this.idle()
        if (!live()) break
        await this.wait(STEP_MS / this.speed)
        if (!live()) break
        const before = this.index
        if (!this.next()) break
        // Let the app render the new `@release`. An app that does not accept it stops the play.
        await this.wait(0)
        if (!live() || this.index === before) break
      }
    } finally {
      if (run === this.run && !this.isDestroying) this.playing = false
      waiter.endAsync(token)
    }
  }

  /** Waits until the map has loaded the tiles in view. */
  private idle(): Promise<void> {
    const map = this.args.map.instance
    if (map.loaded() || !this.args.map.context.alive) return Promise.resolve()
    return new Promise(resolve => {
      const done = () => {
        map.off('idle', done)
        resolve()
      }
      this.wake = done
      map.once('idle', done)
    })
  }

  private wait(ms: number): Promise<void> {
    return new Promise(resolve => {
      const timer = setTimeout(resolve, ms)
      this.wake = () => {
        clearTimeout(timer)
        resolve()
      }
    })
  }

  // The slider: the ticks of the releases, and a year label at the first release of each even year.
  private get ticks() {
    const last = Math.max(1, this.chrono.length - 1)
    return this.chrono.map((release, index) => {
      const year = release.date.slice(0, 4)
      const first = this.chrono[index - 1]?.date.slice(0, 4) !== year
      return {
        style: percent((index / last) * 100),
        changed: this.changed.has(release.id),
        year: first && Number(year) % 2 === 0 ? year : undefined,
      }
    })
  }

  private get position() {
    return (this.index / Math.max(1, this.chrono.length - 1)) * 100
  }

  private get max() {
    return this.chrono.length - 1
  }

  private get thumbStyle() {
    return percent(this.position)
  }

  private get rangeStyle() {
    return htmlSafe(`width: ${this.position}%`)
  }

  /** The releases of each year, the newest first, for the list of the compact design. */
  private get years() {
    const groups: { year: string; releases: ImageryRelease[] }[] = []
    for (const release of this.list.value ?? []) {
      const changed = this.changed
      if (this.only && changed.size && !changed.has(release.id) && release !== this.current) {
        continue
      }
      const year = release.date.slice(0, 4)
      if (groups.at(-1)?.year !== year) groups.push({ year, releases: [] })
      groups.at(-1)!.releases.push(release)
    }
    return groups
  }

  private get back(): string {
    const back = (this.list.value ?? []).findIndex(release => release.id === this.current?.id)
    return back === 0 ? 'Latest' : `${back} back`
  }

  override willDestroy() {
    super.willDestroy()
    this.stop()
  }

  <template>
    <div
      class="meridian-wayback-timeline"
      data-variant={{if this.compact "compact" "bar"}}
      role="group"
      aria-label="Imagery timeline"
      ...attributes
    >
      {{#if this.list.error}}
        <p class="meridian-wayback__status" role="alert">The imagery dates did not load.</p>
      {{else if this.current}}
        {{#if this.compact}}
          <div class="meridian-wayback__row meridian-wayback__row--spread">
            <b class="meridian-wayback__title">Imagery date</b>
            <span class="meridian-wayback__badge">{{this.back}}</span>
          </div>
          <select
            class="meridian-wayback__select"
            aria-label="Imagery release"
            {{on "change" this.onSelect}}
          >
            {{#each this.years as |group|}}
              <optgroup label={{group.year}}>
                {{#each group.releases as |release|}}
                  <option
                    value={{release.id}}
                    selected={{eq release.id this.current.id}}
                  >{{formatDate release.date}}{{if (this.isChanged release) " (changed)"}}</option>
                {{/each}}
              </optgroup>
            {{/each}}
          </select>
          <div class="meridian-wayback__row">
            <PlaybackButtons
              @playing={{this.playing}}
              @onPrevious={{this.previous}}
              @onToggle={{this.toggle}}
              @onNext={{this.next}}
            />
            {{#if this.hasChanges}}
              <Switch @checked={{this.only}} @label="Changes only" @onToggle={{this.toggleOnly}} />
            {{/if}}
          </div>
          {{#if this.note}}<p class="meridian-wayback__muted">{{this.note}}</p>{{/if}}
        {{else}}
          <div class="meridian-wayback__row">
            <PlaybackButtons
              @playing={{this.playing}}
              @onPrevious={{this.previous}}
              @onToggle={{this.toggle}}
              @onNext={{this.next}}
            />
            <div class="meridian-wayback__grow">
              <div class="meridian-wayback__date">Release {{formatDate this.current.date}}</div>
              <div class="meridian-wayback__muted">{{this.note}}</div>
            </div>
            <div class="meridian-wayback__speeds" role="group" aria-label="Speed">
              {{#each SPEEDS as |speed|}}
                <button
                  type="button"
                  class="meridian-wayback__speed"
                  aria-pressed={{if (eq speed this.speed) "true" "false"}}
                  {{on "click" (fn this.setSpeed speed)}}
                >{{speed}}×</button>
              {{/each}}
            </div>
            {{#if this.hasChanges}}
              <Switch
                @checked={{this.only}}
                @label="Changes here only"
                @onToggle={{this.toggleOnly}}
              />
            {{/if}}
          </div>
          <div
            class="meridian-wayback-timeline__track"
            {{on "pointerdown" this.onPointerDown}}
            {{on "pointermove" this.onPointerMove}}
            {{on "pointerup" this.onPointerUp}}
            {{on "pointercancel" this.onPointerUp}}
          >
            <span class="meridian-wayback-timeline__rail">
              <span class="meridian-wayback-timeline__range" style={{this.rangeStyle}}></span>
            </span>
            <span
              class="meridian-wayback-timeline__thumb"
              role="slider"
              tabindex="0"
              aria-label="Imagery release"
              aria-valuemin="0"
              aria-valuemax={{this.max}}
              aria-valuenow={{this.index}}
              aria-valuetext={{formatDate this.current.date}}
              style={{this.thumbStyle}}
              {{on "keydown" this.onKey}}
            ></span>
          </div>
          <div class="meridian-wayback-timeline__ticks" aria-hidden="true">
            {{#each this.ticks as |tick|}}
              <i class={{if tick.changed "is-changed"}} style={{tick.style}}></i>
            {{/each}}
          </div>
          <div class="meridian-wayback-timeline__years" aria-hidden="true">
            {{#each this.ticks as |tick|}}
              {{#if tick.year}}<span style={{tick.style}}>{{tick.year}}</span>{{/if}}
            {{/each}}
          </div>
        {{/if}}
      {{else}}
        <p class="meridian-wayback__status" role="status">Loading imagery dates…</p>
      {{/if}}
    </div>
  </template>
}
