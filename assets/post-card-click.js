/**
 * Handles homepage editorial index row navigation and clean underline topic filtering.
 */
(() => {
	const isTextSelectionActive = () => {
		const selection = window.getSelection();
		return Boolean(
			selection && !selection.isCollapsed && selection.toString().trim().length > 0,
		);
	};

	const installRowClick = () => {
		const rows = document.querySelectorAll(".posts-list .post-row[data-post-url]");
		rows.forEach((row) => {
			row.addEventListener("click", (event) => {
				if (isTextSelectionActive()) return;
				if (event.target.closest('a, button, input, select, textarea, [role="button"]')) {
					return;
				}
				const url = row.getAttribute("data-post-url");
				if (url) window.location.href = url;
			});
		});
	};

	const installTagFilter = () => {
		const filterBar = document.querySelector(".posts-filter-tabs");
		const rows = Array.from(document.querySelectorAll(".posts-list .post-row[data-post-url]"));
		if (!filterBar || rows.length === 0) return;

		const tabs = Array.from(filterBar.querySelectorAll(".filter-tab[data-filter-tag]"));
		const statusEl = document.getElementById("posts-filter-status");
		const totalCount = rows.length;
		let activeTag = "";

		const applyFilter = (nextTag) => {
			activeTag = nextTag || "";
			let visibleCount = 0;

			rows.forEach((row) => {
				const raw = row.getAttribute("data-tags") || "";
				const tags = raw ? raw.split("|") : [];
				const matches = !activeTag || tags.includes(activeTag);
				row.hidden = !matches;
				if (matches) visibleCount += 1;
			});

			tabs.forEach((tab) => {
				const tabTag = tab.getAttribute("data-filter-tag") || "";
				const isActive = tabTag === activeTag;
				tab.classList.toggle("is-active", isActive);
				tab.setAttribute("aria-pressed", isActive ? "true" : "false");
			});

			if (statusEl) {
				statusEl.textContent = activeTag
					? `${visibleCount} / ${totalCount} 篇 · ${activeTag}`
					: `${totalCount} 篇`;
			}
		};

		tabs.forEach((tab) => {
			tab.addEventListener("click", () => {
				const targetTag = tab.getAttribute("data-filter-tag") || "";
				applyFilter(targetTag && targetTag === activeTag ? "" : targetTag);
			});
		});

		const initialTag = new URLSearchParams(window.location.search).get("tag");
		if (initialTag && tabs.some((t) => t.getAttribute("data-filter-tag") === initialTag)) {
			applyFilter(initialTag);
		}
	};

	document.addEventListener("DOMContentLoaded", () => {
		installRowClick();
		installTagFilter();
	});
})();
