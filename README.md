# nationalremodelling.com — Mirror & package scripts

What is included
- mirror_all_pages.sh — Master script that attempts to use sitemap.xml to fetch every public URL, falling back to a recursive wget mirror. Produces a static snapshot (HTML, CSS, JS, images).
- package_project_zip.sh — Creates a sanitized ZIP (excludes .git, node_modules, .env, keys, logs by default).

How to use
1) Make scripts executable:
   chmod +x mirror_all_pages.sh package_project_zip.sh

2) Mirror the live site (example):
   ./mirror_all_pages.sh https://nationalremodelling.ca nr_mirror

3) Package the mirrored output:
   ./package_project_zip.sh nr_mirror nationalremodelling_mirror.zip

4) Serve locally to verify:
   python3 -m http.server --directory "nr_mirror/nationalremodelling.ca" 8080
   Open http://localhost:8080

Notes & next steps
- I don't have your completed site files in this session. If you want the full site files pushed, either:
  - Upload your project archive here and I will package and push it, or
  - Tell me to run the mirror on the live URL (I will provide the mirror and then push), or
  - If you already have the mirrored folder locally, run package_project_zip.sh and then upload the ZIP.

- Confirm if you want me to push these scripts and README to your repo now. If you want me to push a full site, attach the site archive or confirm I should mirror the live site and then push the mirror.

Security reminder
- I will not commit secrets or private keys. If you want .git or node_modules included in the ZIP, tell me explicitly (they are excluded by default).