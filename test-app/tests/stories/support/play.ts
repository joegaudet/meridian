// Helpers for the `play` functions and the templates of the stories.

/**
 * Waits until `check` gives `true`: for a result that comes after a request or a timer. Fails
 * the story with `message` when it does not come in 3 seconds.
 */
export async function eventually(check: () => Promise<boolean>, message: string): Promise<void> {
  const deadline = Date.now() + 3000
  while (!(await check())) {
    if (Date.now() > deadline) throw new Error(message)
    await new Promise(resolve => setTimeout(resolve, 20))
  }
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
