document.addEventListener("DOMContentLoaded", async () => {
  const requiredRole = document.body.dataset.requiredRole;

  if (!requiredRole) return;

  const signinPage = "../signin.html";

  // Check whether an authentication token exists
  if (!AC.getToken()) {
    location.replace(signinPage);
    return;
  }

  try {
    // Verify the token with FastAPI
    const user = await AC.api(AC.endpoints.me);

    // Verify the authenticated user's role
    if (user.role !== requiredRole) {
      location.replace(
        user.role === "client"
          ? "../client/signup.html"
          : "../freelancer/welcome.html"
      );

      return;
    }

    // Update authenticated account information
    AC.updateStore({
      account: {
        id: user.id,
        email: user.email,
        role: user.role
      }
    });

  } catch (error) {
    if (error.status === 401) {
      AC.logout();
      location.replace(signinPage);
    } else {
      AC.toast("Unable to verify your session.");
    }
  }
});