document.addEventListener("DOMContentLoaded", () => {
  const form = document.querySelector("#signinForm");

  if (!form) return;

  const submitButton = form.querySelector(
    'button[type="submit"], button:not([type])'
  );

  form.addEventListener("submit", async (event) => {
    event.preventDefault();

    const data = AC.formToObject(form);

    const originalText = submitButton.textContent;

    submitButton.disabled = true;
    submitButton.textContent = "Signing in...";

    try {
      // Send login credentials to FastAPI
      const result = await AC.api(AC.endpoints.signin, {
        method: "POST",
        body: JSON.stringify({
          email: data.email.trim(),
          password: data.password
        })
      });

      // Save authenticated session
      AC.saveSession(result);

      AC.toast("Signed in successfully!");

      // Redirect according to the user's role
      location.href =
        result.user.role === "client"
          ? "client/signup.html"
          : "freelancer/welcome.html";

    } catch (error) {
      AC.toast(error.message || "Sign-in failed.");

    } finally {
      submitButton.disabled = false;
      submitButton.textContent = originalText;
    }
  });
});