const backend = "https://gemini-tts-api-582647898211.us-central1.run.app";

// Selectors
const mobileToggle = document.getElementById("mobileToggle");
const closeSidebar = document.getElementById("closeSidebar");
const sidebar = document.getElementById("sidebar");
const generateBtn = document.getElementById("generateBtn");
const loader = document.getElementById("loader");
const outputContainer = document.getElementById("outputContainer");
const audioPlayer = document.getElementById("audioPlayer");
const downloadLink = document.getElementById("downloadLink");

const speedSlider = document.getElementById("speed");
const gainSlider = document.getElementById("gain");
const speedValue = document.getElementById("speedValue");
const gainValue = document.getElementById("gainValue");

// Slider Listeners
speedSlider.oninput = () => speedValue.innerText = speedSlider.value + "x";
gainSlider.oninput = () => gainValue.innerText = gainSlider.value + " dB";

// Mobile Sidebar Logic
mobileToggle.onclick = () => sidebar.classList.add("active");
closeSidebar.onclick = () => sidebar.classList.remove("active");

// API Logic
generateBtn.onclick = async () => {
    const content = document.getElementById("content").value.trim();
    if (!content) {
        alert("Please enter a script.");
        return;
    }

    generateBtn.disabled = true;
    loader.style.display = "block";
    outputContainer.classList.remove("visible");

    const payload = {
        content,
        accent: document.getElementById("accent").value,
        voice: document.getElementById("voice").value,
        speed: parseFloat(speedSlider.value),
        gain: parseFloat(gainSlider.value),
        style: document.getElementById("style").value
    };

    try {
        const response = await fetch(`${backend}/generate`, {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify(payload)
        });

        if (!response.ok) throw new Error("Server error");

        const blob = await response.blob();
        const url = URL.createObjectURL(blob);

        audioPlayer.src = url;
        downloadLink.href = url;
        
        outputContainer.classList.add("visible");
        audioPlayer.play();

    } catch (err) {
        alert("Failed to generate speech. Is your backend running?");
    } finally {
        loader.style.display = "none";
        generateBtn.disabled = false;
    }
};