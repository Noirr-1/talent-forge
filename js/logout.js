document.addEventListener("DOMContentLoaded", () => {
  const requiredRole = document.body.dataset.requiredRole;

  if (!requiredRole) return;

  const logoutButton = document.createElement("button");

  logoutButton.type = "button";
  logoutButton.className = "tf-logout-button";
  logoutButton.textContent = "Sign out";

  logoutButton.addEventListener("click", (event) => {
    event.preventDefault();

    sessionStorage.removeItem("talentForgeToken");
    localStorage.removeItem("talentForgeToken");
    localStorage.removeItem("talentForgeWizard");

    window.location.replace("../signin.html");
  });

  document.body.appendChild(logoutButton);
});