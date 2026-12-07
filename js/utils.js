window.AC = {
  API_BASE_URL:
    window.location.hostname === "localhost" ||
    window.location.hostname === "127.0.0.1"
      ? "http://127.0.0.1:8000/api/v1"
      : "/api/v1",

  storeKey: "talentForgeWizard",
  tokenKey: "talentForgeToken",

  // ==========================================
  // PROFILE STORAGE
  // ==========================================

  getStore() {
    try {
      return JSON.parse(
        localStorage.getItem(this.storeKey)
      ) || {};
    } catch {
      return {};
    }
  },

  setStore(data) {
    localStorage.setItem(
      this.storeKey,
      JSON.stringify(data)
    );

    return data;
  },

  updateStore(patch) {
    return this.setStore({
      ...this.getStore(),
      ...patch
    });
  },

  clearStore() {
    localStorage.removeItem(this.storeKey);
  },

  // ==========================================
  // AUTHENTICATION TOKEN
  // ==========================================

  getToken() {
    return sessionStorage.getItem(this.tokenKey) || "";
  },

  setToken(token) {
    if (token) {
      sessionStorage.setItem(this.tokenKey, token);
    } else {
      sessionStorage.removeItem(this.tokenKey);
    }

    localStorage.removeItem(this.tokenKey);
  },

  isAuthenticated() {
    return Boolean(this.getToken());
  },

  saveSession(data) {
    if (!data.access_token || !data.user) {
      throw new Error("Invalid authentication response.");
    }

    this.clearStore();
    this.setToken(data.access_token);

    this.updateStore({
      account: {
        id: data.user.id,
        email: data.user.email,
        role: data.user.role
      }
    });
  },

  logout() {
    this.setToken("");
    this.clearStore();
  },

  // ==========================================
  // UI UTILITIES
  // ==========================================

  escapeHtml(value = "") {
    const d = document.createElement("div");

    d.textContent = String(value);

    return d.innerHTML;
  },

  toast(message) {
    let t = document.querySelector(".toast");

    if (!t) {
      t = document.createElement("div");
      t.className = "toast";
      document.body.appendChild(t);
    }

    t.textContent = message;
    t.classList.add("show");

    setTimeout(() => {
      t.classList.remove("show");
    }, 2400);
  },

  formToObject(form) {
    return Object.fromEntries(
      new FormData(form).entries()
    );
  },

  // ==========================================
  // API COMMUNICATION
  // ==========================================

  async api(path, options = {}) {
    const headers = {
      ...(options.body instanceof FormData
        ? {}
        : {
            "Content-Type": "application/json"
          }),
      ...(options.headers || {})
    };

    const token = this.getToken();

    if (token) {
      headers.Authorization = `Bearer ${token}`;
    }

    let response;

    try {
      response = await fetch(
        `${this.API_BASE_URL}${path}`,
        {
          ...options,
          headers
        }
      );
    } catch {
      throw new Error(
        "Unable to connect to the server. Please try again."
      );
    }

    const text = await response.text();

    let data = {};

    try {
      data = text ? JSON.parse(text) : {};
    } catch {
      data = {
        message: text
      };
    }

    if (!response.ok) {
      let message =
        data.detail ||
        data.message ||
        `Request failed (${response.status})`;

      if (Array.isArray(message)) {
        message = message
          .map(item => item.msg || "Invalid input")
          .join(". ");
      }

      if (
        response.status === 401 &&
        path !== this.endpoints.signin &&
        path !== this.endpoints.signup
      ) {
        this.logout();
      }

      const error = new Error(message);
      error.status = response.status;

      throw error;
    }

    return data;
  },

  // ==========================================
  // API ENDPOINTS
  // ==========================================

  endpoints: {
    signup: "/auth/register",
    signin: "/auth/login",
    me: "/auth/me",

    freelancerProfile: "/freelancer/profile",
    education: "/education",

    skills: "/skills",
    freelancerSkills: "/freelancer/skills",

    interests: "/interests",
    freelancerInterests: "/freelancer/interests",

    careerGoals: "/career-goals",
    clientProfile: "/client/profile",

    completeProfile: "/freelancer/profile/complete",
    cv: "/freelancer/cv",

    aiProfileAnalysis: "/ai/profile-analysis"
  }
};