# Demo release: Render, Android, and web

This deployment is for demonstration with dummy data only. Do not enter real
maternal or child health information. The starter deployment uses SQLite on a
persistent disk and is not a production health-data environment.

## Deploy the backend and web app

1. Push the `flutter-frontend` branch to GitHub.
2. In Render, choose **New + → Blueprint**, connect the repository and select
   `flutter-frontend`.
3. Set the Blueprint Path to
   `flutter_2026/capstone/maternal_child_health_app/render.yaml`.
4. Enter the requested first-admin values:
   - Full name: two names made of letters.
   - Email: a valid email address.
   - Phone: 10 digits starting with `07`.
   - Staff ID: a unique ID, such as `ADM-001`.
   - Password: a unique password of at least 12 characters.
5. Review the services and disk. The API requires a persistent disk so its
   SQLite database survives restarts; Render may charge for the selected plan
   and disk. Confirm the cost in Render before creating the services.
6. Wait for both services to finish deploying. The blueprint expects these
   default URLs:
   - API: `https://maternal-child-health-api.onrender.com`
   - Web app: `https://maternal-child-health-web.onrender.com`

If Render assigns different URLs, update `MCH_CORS_ORIGINS` on the API to the
web app's exact origin and update the API URL in the web service's build command.
Then redeploy the web app.

Sign in to the demo as the initial admin using the name or email and password
you entered in Render. Create health-worker accounts from the admin panel.
No default demonstration accounts are created on the hosted server.

## Build an Android APK locally

In PowerShell, replace the API URL if Render assigned a different one:

```powershell
cd "C:\Users\Owachken\Desktop\teaching\flutter_2026\capstone\maternal_child_health_app\app"
flutter pub get
flutter build apk --release --dart-define=API_BASE_URL=https://maternal-child-health-api.onrender.com
```

The APK is at:

```text
app\build\app\outputs\flutter-apk\app-release.apk
```

This project currently signs Android release builds with the debug signing
configuration. Use this APK only for demo installation by trusted colleagues;
configure a private release keystore before Play Store publication or long-term
distribution. Share the APK through a restricted Drive link rather than as an
email attachment. Recipients may need to allow installation from their browser
or file manager.

The web app is built by the Render Blueprint and can be shared using its public
URL. Both builds should use the same hosted API. Keep the Render admin password
private and use dummy records for the demo.
