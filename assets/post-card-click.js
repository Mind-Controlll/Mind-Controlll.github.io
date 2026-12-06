/**
 * Handles homepage editorial index row navigation and macro-category filtering
 * while preserving granular per-post tags on each entry.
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

	const installCategoryFilter = () => {
		const filterBar = document.querySelector(".posts-filter-tabs");
		const rows = Array.from(document.querySelectorAll(".posts-list .post-row[data-post-url]"));
		if (!filterBar || rows.length === 0) return;

		const tabs = Array.from(filterBar.querySelectorAll(".filter-tab[data-filter-category]"));
		const statusEl = document.getElementById("posts-filter-status");
		const emptyEl = document.getElementById("posts-empty-state");
		const totalCount = rows.length;
		let activeCategory = "";

		const applyFilter = (nextCategory) => {
			activeCategory = nextCategory || "";
			let visibleCount = 0;

			rows.forEach((row) => {
				const rowCat = row.getAttribute("data-category") || "";
				const matches = !activeCategory || rowCat === activeCategory;
				row.hidden = !matches;
				if (matches) visibleCount += 1;
			});

			tabs.forEach((tab) => {
				const tabCat = tab.getAttribute("data-filter-category") || "";
				const isActive = tabCat === activeCategory;
				tab.classList.toggle("is-active", isActive);
				tab.setAttribute("aria-pressed", isActive ? "true" : "false");
			});

			if (emptyEl) {
				emptyEl.hidden = visibleCount > 0;
			}

			if (statusEl) {
				statusEl.textContent = activeCategory
					? `${visibleCount} / ${totalCount} 篇 · ${activeCategory}`
					: `${totalCount} 篇`;
			}
		};

		tabs.forEach((tab) => {
			tab.addEventListener("click", () => {
				const targetCat = tab.getAttribute("data-filter-category") || "";
				applyFilter(targetCat && targetCat === activeCategory ? "" : targetCat);
			});
		});

		const params = new URLSearchParams(window.location.search);
		const initialCat = params.get("category");
		if (initialCat && tabs.some((t) => t.getAttribute("data-filter-category") === initialCat)) {
			applyFilter(initialCat);
		}
	};

	document.addEventListener("DOMContentLoaded", () => {
		installRowClick();
		installCategoryFilter();
	});
})();
