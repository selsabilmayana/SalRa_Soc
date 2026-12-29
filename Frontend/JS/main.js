// Get the numbers from the backend
fetch("/api/stats")
  .then(response => response.json())
  .then(data => {
    document.getElementById("assets-count").textContent = data.assets;
    document.getElementById("events-count").textContent = data.events;
    document.getElementById("alerts-count").textContent = data.alerts;
    document.getElementById("vulns-count").textContent = data.vulnerabilities;
  })
  .catch(error => console.log("Backend not ready yet:", error));