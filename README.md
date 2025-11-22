# 🎓 StudyReady-Assistant

**StudyReady-Assistant** is a student-focused **PowerShell automation tool** that creates an instant study-ready environment with one command.  
Instead of manually navigating folders, searching for subject files, and opening study tools—this script automatically finds relevant materials, opens them, and launches essential study platforms for you.

It adapts to **any folder structure**, scans for files matching your chosen subject, opens all related material (PDF, PPTX, DOCX, etc.), and displays everything using clean, readable relative paths.  
It also launches **ChatGPT**, **NotebookLM**, and **Pomofocus.io** for AI-assisted learning and focused productivity, with optional **Programmer Mode** and **Vibe Mode** for enhanced workspace setup.

---

## ✨ Key Features

- 📎 **Smart subject matching** — scans through all educational material and finds files based on subject name
- 📂 **Automatically adapts** to any folder structure
- 📄 **Opens all relevant study files** (PDF, PPTX, DOCX, etc.) without duplicates  
- 🧭 **Clean output display** — shows short relative paths, not full system paths  
- 💻 **Workspace Boost Options:**
  - 🎧 **Vibe Mode** → Opens Spotify Web Player  
  - 💻 **Programmer Mode** → Opens Visual Studio Code  
- 🕒 **Always launches**:
  - ChatGPT  
  - NotebookLM  
  - Pomofocus.io  

---

## 🎯 Example Use Case

A student wants to study *Computer Networks*. They run the script and simply type the subject name.  
The script then:

✔️ Searches through all educational folders  
✔️ Finds all files and folders containing *Networks*  
✔️ Opens relevant PDFs, lectures, books, and sections automatically  
✔️ Launches ChatGPT and NotebookLM for AI assistance  
✔️ Starts Pomofocus for time tracking and focus  
🚀 The student is instantly ready to study—without browsing or searching.

---

## ⚙️ Setup Instructions

### 1️⃣ Place the script anywhere (Desktop, Documents, etc.)

### 2️⃣ Update your root folder path inside the script:

```powershell
$RootPath = "C:\Users\YourName\Desktop\University"
````

### 3️⃣ Run the script from PowerShell:

```powershell
cd "C:\Path\To\Script"
.\StudyReady-Assistant.ps1
```

---

## 📌 Productivity Modes

| Mode               | Function                                    |
| ------------------ | ------------------------------------------- |
| 🎧 Vibe Mode       | Opens Spotify Web Player                    |
| 💻 Programmer Mode | Opens Visual Studio Code                    |
| ⏱️ Always          | Opens ChatGPT, NotebookLM, and Pomofocus.io |

---

## 💡 Notes

* Works with any folder structure—no need for specially organized directories
* Supports any file types opened by default apps (PDF, PPTX, DOCX, etc.)
* Smartly skips duplicates
* Displays folder names and content in a minimal clean format

---

## 🧑‍💻 Author

**Youssef Sherif Wahib**
PowerShell Automation | Study Productivity | AI-Assisted Learning

📧 *[LinkedIn – Contact Me](https://www.linkedin.com/in/youssef-sherif-wahib-7277191bb)*

Always happy to refine it! 🚀
