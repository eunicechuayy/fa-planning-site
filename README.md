# Financial planning website

A responsive one-page website template for a financial planning firm, built as a single HTML file with inline CSS and vanilla JavaScript.

**Live site:** https://eunicechuayy.github.io/fa-planning-site/

> The firm name, trust figures, testimonials and contact details are placeholders. The enquiry form is in demo mode and sends nothing.

## Preview locally

Open `index.html` in a browser. To serve it at `http://localhost:8765` on Windows:

```powershell
powershell -ExecutionPolicy Bypass -File .claude/serve.ps1
```

## Customise

- **Firm name:** find and replace `[Your Firm Name]` in `index.html`.
- **Form:** set `FORM_ACTION` near the top of `index.html` to your own endpoint, such as a [Formspree](https://formspree.io) form.
- **Colours:** edit the `:root` block. The logo and favicon have their own colour values.
- **Content:** search for `REPLACE` to find testimonials, trust figures, contact details, social links and legal links.

Before using it for a real firm, publish a Privacy Policy and check that your regulator allows the testimonials and claims you include.

## Deployment

`.github/workflows/deploy.yml` runs on pushes to `main` and on pull requests. It checks the page and looks for committed secret files. Pushes to `main` then deploy `index.html` to GitHub Pages.
