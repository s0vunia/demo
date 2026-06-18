document.addEventListener("click", (event) => {
    const ignored = event.target.closest("a, button, input, select, textarea, label, form");
    if (ignored) {
        return;
    }

    const row = event.target.closest("[data-edit-url]");
    if (row) {
        window.location.href = row.dataset.editUrl;
    }
});

document.addEventListener("submit", (event) => {
    const form = event.target;
    const message = form.dataset.confirm;
    if (message && !window.confirm(message)) {
        event.preventDefault();
    }
});
