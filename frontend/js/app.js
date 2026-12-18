
const donorForm = document.getElementById("donorForm");
const API_BASE_URL =
    window.location.port === "5500"
        ? "http://127.0.0.1:5000"
        : "";
if (donorForm) {
    donorForm.addEventListener("submit", async function (event) {
        event.preventDefault();

        const message = document.getElementById("formMessage");

        const donorData = {
            name: document.getElementById("fullName").value.trim(),
            age: Number(document.getElementById("age").value),
            gender: document.getElementById("gender").value,
            blood_group: document.getElementById("bloodGroup").value,
            phone: document.getElementById("phone").value.trim(),
            email: document.getElementById("email").value.trim(),
            city: document.getElementById("city").value.trim(),
            address: document.getElementById("address").value.trim(),
            availability: document.getElementById("availability").checked
        };

        // Frontend age validation
        if (donorData.age < 18 || donorData.age > 65) {
            message.textContent =
                "Please enter an age between 18 and 65.";
            message.style.color = "red";
            return;
        }

        message.textContent = "Registering donor...";
        message.style.color = "blue";

        try {
            const response = await fetch(
                `${API_BASE_URL}/api/donors`,
                {
                    method: "POST",
                    headers: {
                        "Content-Type": "application/json"
                    },
                    body: JSON.stringify(donorData)
                }
            );

            const result = await response.json();

            if (!response.ok) {
                throw new Error(result.message || "Registration failed");
            }

            message.textContent =
                result.message + " Your donor ID is " + result.donor_id;

            message.style.color = "green";

            donorForm.reset();

        } catch (error) {
            message.textContent = error.message;
            message.style.color = "red";
        }
    });
}


// Donor dashboard availability interaction

const availabilityToggle =
    document.getElementById("availabilityToggle");

const availabilityText =
    document.getElementById("availabilityText");

if (availabilityToggle && availabilityText) {
    availabilityToggle.addEventListener("change", function () {

        if (availabilityToggle.checked) {
            availabilityText.textContent = "Available";
            availabilityText.style.color = "#166534";
        } else {
            availabilityText.textContent = "Not Available";
            availabilityText.style.color = "#c62828";
        }

    });
}


// Demo logout interaction

const logoutButton = document.getElementById("logoutButton");

if (logoutButton) {
    logoutButton.addEventListener("click", function () {
        alert("Demo logout. Authentication will be implemented in Flask.");
    });
}
