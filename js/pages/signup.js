document.addEventListener("DOMContentLoaded", () => {
  const form = document.querySelector("#signupForm");

  if (!form) return;

  const roleSelect = form.querySelector('[name="role"]');
  const submitButton = form.querySelector('[type="submit"]');

  const requestedRole = new URLSearchParams(
    window.location.search
  ).get("role");

  // Preserve role selection from the previous page
  if (
    roleSelect &&
    ["freelancer", "client"].includes(requestedRole)
  ) {
    roleSelect.value = requestedRole;
  }

  form.addEventListener("submit", async (event) => {
    event.preventDefault();

    const data = AC.formToObject(form);

    // Validate password confirmation
    if (data.password !== data.confirmPassword) {
      AC.toast("Passwords do not match.");
      return;
    }

    // Validate password length
    if (data.password.length < 8) {
      AC.toast("Password must contain at least 8 characters.");
      return;
    }

    const originalText = submitButton.textContent;

    submitButton.disabled = true;
    submitButton.textContent = "Creating account...";

    try {
      // Send registration request to FastAPI
      const result = await AC.api(AC.endpoints.signup, {
        method: "POST",
        body: JSON.stringify({
          email: data.email.trim(),
          password: data.password,
          role: data.role
        })
      });

      // Save authenticated session
      AC.saveSession(result);

      AC.toast("Account created successfully!");

      // Redirect according to the authenticated role
      location.href =
        result.user.role === "client"
          ? "client/signup.html"
          : "freelancer/welcome.html";

    } catch (error) {
      AC.toast(error.message || "Registration failed.");

    } finally {
      submitButton.disabled = false;
      submitButton.textContent = originalText;
    }
  });
});