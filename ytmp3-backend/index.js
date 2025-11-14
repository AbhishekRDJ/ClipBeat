const express = require("express");
const cors = require("cors");
const { spawn } = require("child_process");

process.env.YTDLP_NO_UPDATE = "1"; // disable update warnings

const app = express();
app.use(cors());
app.use(express.json());

app.post("/convert", async (req, res) => {
    const { url } = req.body;

    if (!url) {
        return res.status(400).json({ error: "URL is required" });
    }

    try {
        res.setHeader("Content-Type", "audio/mpeg");
        res.setHeader("Content-Disposition", "attachment; filename=clipbeat.mp3");

        const args = [
            url,

            // Prefer DASH audio first (itag 140) → clean AAC source
            "-f", "140/bestaudio/best",

            // Convert to MP3
            "--extract-audio",
            "--audio-format", "mp3",
            "--audio-quality", "0",

            // Output to stdout
            "-o", "-",

            // Short/HLS fixes
            "--downloader", "ffmpeg",
            "--hls-prefer-ffmpeg",

            // Bypass YouTube blocking
            "--add-header", "User-Agent: com.google.android.youtube/19.08.36 (Linux; U; Android 13; Pixel 7)",
            "--add-header", "Accept-Language: en-US,en;q=0.9",
            "--add-header", "Referer: https://www.youtube.com/",
        ];

        console.log("Running yt-dlp with args:", args);

        const process = spawn("yt-dlp", args);

        process.stdout.pipe(res); // stream MP3 output to Flutter

        process.stderr.on("data", (data) => {
            console.log("yt-dlp error:", data.toString());
        });

        process.on("close", (code) => {
            console.log("yt-dlp finished with code:", code);
        });

    } catch (err) {
        console.error("Backend error:", err);
        res.status(500).json({ error: "Conversion failed" });
    }
});

app.listen(5000, () => {
    console.log("Server running on port 5000");
});
