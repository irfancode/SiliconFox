const USER_JS_URL = "https://raw.githubusercontent.com/irfan/SiliconFox/main/user.js";
const INSTALL_SCRIPT_URL = "https://raw.githubusercontent.com/irfan/SiliconFox/main/installer/install.sh";

const statusCard = document.getElementById("statusCard");
const statusIcon = document.getElementById("statusIcon");
const statusText = document.getElementById("statusText");
const installBtn = document.getElementById("installBtn");

async function checkProfiles() {
  statusCard.classList.add("checking");
  statusIcon.textContent = "🔍";
  statusText.textContent = "Checking for Firefox profiles...";

  try {
    const response = await fetch("http://localhost:0/check-profiles");
    if (response.ok) {
      const data = await response.json();
      if (data.profiles && data.profiles.length > 0) {
        statusIcon.textContent = "✅";
        statusText.textContent = `Found ${data.profiles.length} Firefox profile(s)`;
        statusCard.classList.remove("checking");
        statusCard.classList.add("success");
        installBtn.disabled = false;
        return;
      }
    }
  } catch (e) {
    // Native messaging not available, show download option
  }

  // Fallback: show download/install option
  statusIcon.textContent = "📥";
  statusText.textContent = "Click to download the installer";
  statusCard.classList.remove("checking");
  installBtn.disabled = false;
  installBtn.querySelector(".btn-text").textContent = "Download Installer";
}

installBtn.addEventListener("click", async () => {
  installBtn.disabled = true;
  installBtn.querySelector(".btn-text").textContent = "Downloading...";
  statusIcon.textContent = "⏳";
  statusText.textContent = "Preparing installer...";

  try {
    // Download the install script
    const response = await fetch(INSTALL_SCRIPT_URL);
    if (!response.ok) throw new Error("Failed to download installer");

    const scriptContent = await response.text();
    const blob = new Blob([scriptContent], { type: "text/plain" });
    const url = URL.createObjectURL(blob);

    // Trigger download
    const downloadUrl = URL.createObjectURL(blob);
    const a = document.createElement("a");
    a.href = downloadUrl;
    a.download = "siliconfox-installer.sh";
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);
    URL.revokeObjectURL(downloadUrl);

    statusIcon.textContent = "✅";
    statusText.textContent = "Installer downloaded! Run it from Terminal.";
    statusCard.classList.add("success");
    installBtn.classList.add("installed");
    installBtn.querySelector(".btn-icon").textContent = "🎉";
    installBtn.querySelector(".btn-text").textContent = "Downloaded!";

    // Show instructions
    setTimeout(() => {
      statusText.innerHTML = "Open Terminal and run:<br><code style='color: var(--accent-primary);'>bash ~/Downloads/siliconfox-installer.sh</code>";
    }, 1000);

  } catch (error) {
    statusIcon.textContent = "❌";
    statusText.textContent = "Download failed. Check your internet connection.";
    installBtn.disabled = false;
    installBtn.querySelector(".btn-text").textContent = "Try Again";
  }
});

// Initialize
checkProfiles();
