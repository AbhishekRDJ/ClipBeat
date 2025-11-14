const express = require("express");
const cors = require("cors");

const app = express();
app.use(cors());
app.use(express.json());

app.post("/convert", (req, res) => {
    const { url } = req.body;

    if (!url) {
        return res.status(400).json({ error: "URL is required" });
    }

    return res.json({
        success: true,
        message: "Backend working",
        receivedUrl: url
    });
});

app.get("/", (req, res) => {
    return res.json({
        success: true,
        message: "Backend working"
    });
});

app.listen(5000, () => {
    console.log("Server running on port 5000");
});
