# Antigravity Cockpit Web

A Flutter Web port of the [Antigravity Cockpit VS Code Extension](https://github.com/jlcodes99/vscode-antigravity-cockpit), designed to monitor Google Antigravity AI quotas directly from your browser.

## Features

*   **Dashboard View:** Visual cards showing remaining quota, reset times, and status.
*   **Grouping:** Automatically groups models (e.g., Gemini, Claude) for cleaner visualization.
*   **Dark Mode:** Matches the VS Code extension's aesthetic.
*   **Mock Mode:** Verify the UI without a live API connection.

## Configuration

To use the live API features (Authenticating with Google and fetching real quotas), you must configure a Google Cloud Project:

1.  **Create a Project** in the [Google Cloud Console](https://console.cloud.google.com/).
2.  **Enable APIs:** Enable the `Cloud Code API` (if visible) or ensure you have access to the relevant internal APIs used by Cloud Code.
    *   *Note:* The extension uses `cloudcode-pa.googleapis.com`, which is an internal API. Access depends on your account's allowlisting.
3.  **Create OAuth Credentials:**
    *   Go to **APIs & Services > Credentials**.
    *   Create **OAuth client ID**.
    *   Select **Web application**.
    *   Add your hosting URL (e.g., `https://yourname.github.io` or `http://localhost:xxxx`) to **Authorized JavaScript origins**.
4.  **Update Code:**
    *   Open `lib/services/api_service.dart` and replace `_kClientId` with your new Client ID.
    *   Open `web/index.html` and replace the `google-signin-client_id` meta tag content.

## Deployment to GitHub Pages

1.  **Build the App:**
    ```bash
    flutter build web --wasm --base-href "/<repo-name>/"
    ```
    Replace `<repo-name>` with your GitHub repository name (e.g., `/antigravity-cockpit-web/`).

2.  **Deploy:**
    *   Upload the contents of `build/web` to your repository (either the `gh-pages` branch or the `docs/` folder on `main`).
    *   Enable GitHub Pages in your repository settings.

## Development

```bash
# Run in debug mode (Mock Mode recommended for testing UI)
flutter run -d web-server
```
