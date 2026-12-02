// Helpers for the `play` functions and the templates of the stories.
import { settled } from '@jig-ts/ember'

/** Types `text` in the first input of the story, as a user does. */
export async function type(element: HTMLElement, text: string): Promise<void> {
  const input = element.querySelector('input')
  if (!input) throw new Error('The story has no input.')
  input.focus()
  input.value = text
  input.dispatchEvent(new Event('input', { bubbles: true }))
  await settled()
}

/** Waits for an element that matches `selector`. Fails the story when none comes. */
export async function expectElement(element: HTMLElement, selector: string): Promise<void> {
  const deadline = Date.now() + 2000
  while (!element.querySelector(selector)) {
    if (Date.now() > deadline) throw new Error(`No element matches ${selector}.`)
    await new Promise(resolve => setTimeout(resolve, 20))
  }
}

/**
 * A list with one key. Some arguments apply only when MapLibre makes the object, so a story
 * puts the component in `{{#each (remake …) key="@identity"}}`: a new key makes a new object.
 */
export const remake = (...values: unknown[]): string[] => [values.join('|')]
