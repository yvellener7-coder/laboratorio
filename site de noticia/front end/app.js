// frontend/app.js
const API_BASE = 'http://127.0.0.1:5000/api';
let token = localStorage.getItem('token');
let currentUser = null;

// Verificar se está logado
function checkAuth() {
  if (!token) {
    window.location.href = 'index.html';
  }
}

// Logout
function logout() {
  localStorage.removeItem('token');
  window.location.href = 'index.html';
}

// Fetch com autenticação
async function apiFetch(endpoint, options = {}) {
  const config = {
    headers: {
      'Content-Type': 'application/json',
      'Authorization': `Bearer ${token}`
    },
    ...options
  };

  const res = await fetch(API_BASE + endpoint, config);
  if (res.status === 401) {
    logout();
    return null;
  }
  return res.json();
}

// Dark Mode
function toggleDarkMode() {
  document.body.classList.toggle('dark-mode');
  localStorage.setItem('darkMode', document.body.classList.contains('dark-mode'));
}

// Inicializar dark mode
if (localStorage.getItem('darkMode') === 'true') {
  document.body.classList.add('dark-mode');
}