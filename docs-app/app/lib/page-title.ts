/** Sets the document title. Used as a helper in the page template. */
export function pageTitle(title: string): undefined {
  document.title = `${title} · Meridian guide`
  return
}
