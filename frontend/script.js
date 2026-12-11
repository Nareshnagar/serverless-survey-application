
const API_BASE_URL = "https://5tnmtuwny5.execute-api.ap-south-1.amazonaws.com";

const surveyForm = document.getElementById("surveyForm");
const surveyList = document.getElementById("surveyList");
const messageBox = document.getElementById("message");
const createButton = document.getElementById("createButton");
const refreshButton = document.getElementById("refreshButton");

// Display application messages.
function showMessage(message, type = "success") {
    messageBox.textContent = message;
    messageBox.className = `message ${type}`;
    messageBox.hidden = false;
}

function clearMessage() {
    messageBox.hidden = true;
    messageBox.textContent = "";
}

// Escape text before inserting it into HTML.
function escapeHTML(value) {
    return String(value ?? "").replace(/[&<>"']/g, character => ({
        "&": "&amp;",
        "<": "&lt;",
        ">": "&gt;",
        '"': "&quot;",
        "'": "&#39;"
    })[character]);
}

// Retrieve surveys from API Gateway.
async function loadSurveys() {
    surveyList.innerHTML = '<div class="loading">Loading surveys...</div>';

    try {
        const response = await fetch(`${API_BASE_URL}/surveys`);
        const data = await response.json();

        if (!response.ok) {
            throw new Error(data.message || "Unable to retrieve surveys.");
        }

        displaySurveys(data.surveys || []);
    } catch (error) {
        surveyList.innerHTML =
            '<div class="empty-state">Unable to load surveys. Please try again.</div>';

        showMessage(error.message, "error");
    }
}

// Display survey cards.
function displaySurveys(surveys) {
    if (!surveys.length) {
        surveyList.innerHTML =
            '<div class="empty-state">No surveys found. Create your first survey above.</div>';
        return;
    }

    surveyList.innerHTML = surveys.map(survey => {
        const questions = Array.isArray(survey.questions)
            ? survey.questions
            : [];

        const questionHTML = questions.map(question =>
            `<li>${escapeHTML(question)}</li>`
        ).join("");

        const createdDate = survey.created_at
            ? new Date(survey.created_at).toLocaleString()
            : "Date unavailable";

        return `
            <article class="survey-card">
                <h3>${escapeHTML(survey.title)}</h3>
                <p>${escapeHTML(survey.description || "No description provided.")}</p>

                <div class="survey-meta">
                    Created: ${escapeHTML(createdDate)}
                </div>

                <strong>Questions (${questions.length})</strong>
                <ul>${questionHTML}</ul>

                <button
                    class="btn btn-delete"
                    type="button"
                    data-survey-id="${escapeHTML(survey.survey_id)}"
                >
                    Delete Survey
                </button>
            </article>
        `;
    }).join("");
}

// Create a new survey.
surveyForm.addEventListener("submit", async event => {
    event.preventDefault();
    clearMessage();

    const title = document.getElementById("title").value.trim();
    const description = document.getElementById("description").value.trim();

    const questions = document.getElementById("questions").value
        .split("\n")
        .map(question => question.trim())
        .filter(question => question.length > 0);

    if (!title) {
        showMessage("Please enter a survey title.", "error");
        return;
    }

    if (questions.length === 0) {
        showMessage("Please enter at least one question.", "error");
        return;
    }

    createButton.disabled = true;
    createButton.textContent = "Creating...";

    try {
        const response = await fetch(`${API_BASE_URL}/surveys`, {
            method: "POST",
            headers: {
                "Content-Type": "application/json"
            },
            body: JSON.stringify({
                title,
                description,
                questions
            })
        });

        const data = await response.json();

        if (!response.ok) {
            throw new Error(data.message || "Survey creation failed.");
        }

        surveyForm.reset();
        showMessage("Survey created successfully!", "success");

        await loadSurveys();

    } catch (error) {
        showMessage(error.message, "error");
    } finally {
        createButton.disabled = false;
        createButton.textContent = "Create Survey";
    }
});

// Delete a survey using event delegation.
surveyList.addEventListener("click", async event => {
    const button = event.target.closest("[data-survey-id]");

    if (!button) return;

    const surveyId = button.dataset.surveyId;

    if (!confirm("Are you sure you want to delete this survey?")) {
        return;
    }

    button.disabled = true;
    button.textContent = "Deleting...";

    try {
        const response = await fetch(
            `${API_BASE_URL}/surveys/${encodeURIComponent(surveyId)}`,
            { method: "DELETE" }
        );

        const data = await response.json();

        if (!response.ok) {
            throw new Error(data.message || "Survey deletion failed.");
        }

        showMessage("Survey deleted successfully!", "success");
        await loadSurveys();

    } catch (error) {
        showMessage(error.message, "error");
        button.disabled = false;
        button.textContent = "Delete Survey";
    }
});

// Refresh survey list.
refreshButton.addEventListener("click", () => {
    clearMessage();
    loadSurveys();
});

// Load surveys when the page opens.
loadSurveys();
