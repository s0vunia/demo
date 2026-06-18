const filterForm = document.querySelector("[data-auto-filter]");

if (filterForm) {
    let timer = 0;

    const submitFilter = () => {
        const formData = new FormData(filterForm);
        const params = new URLSearchParams();

        for (const [key, value] of formData.entries()) {
            if (value !== "" && value !== "0") {
                params.set(key, value);
            }
        }

        const query = params.toString();
        window.location.href = query ? `${filterForm.action}?${query}` : filterForm.action;
    };

    filterForm.addEventListener("input", (event) => {
        if (event.target.matches("input")) {
            clearTimeout(timer);
            timer = window.setTimeout(submitFilter, 350);
        }
    });

    filterForm.addEventListener("change", submitFilter);
}
