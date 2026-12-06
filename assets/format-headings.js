/**
 * Preserves clean heading metadata for TOC without injecting bureaucratic
 * numbering on CV/Archive pages or forcing italics on C++/CUDA terms.
 */
document.addEventListener("DOMContentLoaded", () => {
	const section = document.querySelector("article > section");
	if (!section) return;

	const path = window.location.pathname.replace(/\/+$/, "/");
	const isBlogArticle = path.startsWith("/Blog/") && path !== "/Blog/";
	if (!isBlogArticle) return;

	const headings = Array.from(
		section.querySelectorAll("h2, h3, h4, h5, h6"),
	).filter((h) => !h.closest('[role="doc-bibliography"]'));

	headings.forEach((heading) => {
		heading.dataset.headingTitle = heading.textContent.trim();
	});
});
