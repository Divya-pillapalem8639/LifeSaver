const searchForm = document.getElementById("searchForm");
const API_BASE_URL =
    window.location.port === "5500"
        ? "http://127.0.0.1:5000"
        : "";

if (searchForm) {
    searchForm.addEventListener("submit", async function (event) {
        event.preventDefault();

        const bloodGroup =
            document.getElementById("searchBloodGroup").value;

        const city =
            document.getElementById("searchCity").value.trim();

        const message =
            document.getElementById("searchMessage");

        const resultsContainer =
            document.getElementById("donorResults");

        message.textContent = "Searching donors...";
        message.style.color = "blue";
        resultsContainer.replaceChildren();

        try {
            const params = new URLSearchParams({
                blood_group: bloodGroup,
                city: city
            });

            const response = await fetch(
                `${API_BASE_URL}/api/donors?${params.toString()}`
            );

            const result = await response.json();

            if (!response.ok) {
                throw new Error(result.message || "Search failed");
            }

            if (result.donors.length === 0) {
                message.textContent = "No matching donors found.";
                message.style.color = "red";
                resultsContainer.textContent =
                    "Try another blood group or city.";
                return;
            }

            message.textContent =
                `${result.total_donors} matching donor(s) found.`;
            message.style.color = "green";

            result.donors.forEach(donor => {
                const card = document.createElement("article");
                card.className = "donor-card";

                const heading = document.createElement("h3");
                heading.textContent = `${donor.blood_group} Donor`;

                const name = document.createElement("p");
                name.textContent = `Name: ${donor.name}`;

                const age = document.createElement("p");
                age.textContent = `Age: ${donor.age}`;

                const donorCity = document.createElement("p");
                donorCity.textContent = `City: ${donor.city}`;

                card.append(heading, name, age, donorCity);
                resultsContainer.appendChild(card);
            });

        } catch (error) {
            message.textContent = error.message;
            message.style.color = "red";
        }
    });
}
