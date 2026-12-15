# Rules for Claude in this repo

- At the start of every session, check out `main` and pull the latest (`git checkout main && git pull`).
- Work directly on `main`: commit and push to `main`. No feature branches or pull requests.
- Hero video: it is the right column of the hero in `index.html` (`<figure class="hero-video">`), an AI-generated 3D animation made in Canva (no cigarette, no on-screen text). To change it, replace `assets/video/hero.mp4` (H.264, about 1120x640, under 3 MB) and `assets/video/hero-poster.jpg`, then fix the caption times in `STEPS` in the page script (the caption turns amber when the robot asks and green when it is approved).
- Resume: `resume/resume.html` must print to exactly 2 pages. After any edit, rebuild the PDF (see README) and check the page count.
