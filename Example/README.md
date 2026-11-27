# Example app for Maestra SDK for iOS

This is an example of SDK [integration](https://developers.maestra.io/docs/ios-sdk-integration).

## Getting started

### Launching the application

The app uses SPM to integrate the Maestra SDK from this checkout: the package is referenced as a local path (`..`), so the Example always builds against the sources next to it.

1. [Clone ios-sdk repository](https://github.com/maestra-io/ios-sdk).
2. Open `ios-sdk/Example/Example.xcodeproj`.
3. [Configure your endpoints](https://developers.maestra.io/docs/add-ios-integration), copy `Config/Local.xcconfig.example` to `Config/Local.xcconfig` (git-ignored) and set your endpoint (`MAESTRA_EXAMPLE_ENDPOINT`) and API domain (`MAESTRA_EXAMPLE_DOMAIN`) there.
4. Build and run.

Now you can test the in-apps configured in your account on the simulator.
To run the application on a real device and try push notifications, follow the instructions below.

### Setting up the Example application with your personal account (to run on a real device)

1. In `Config/Local.xcconfig` (copy it from `Config/Local.xcconfig.example` if you haven't yet) set your [team](https://developers.maestra.io/docs/ios-get-keys) (`DEVELOPMENT_TEAM`), app bundle id (`MAESTRA_EXAMPLE_BUNDLE_ID`), and the endpoint (`MAESTRA_EXAMPLE_ENDPOINT`) and API domain (`MAESTRA_EXAMPLE_DOMAIN`) [configured in your account](https://developers.maestra.io/docs/add-ios-integration). The extension bundle ids and the App Group are derived from the bundle id.
2. In your team, register the App IDs `<bundle id>`, `<bundle id>.MaestraNotificationServiceExtension`, `<bundle id>.MaestraNotificationContentExtension` and the App Group `group.io.maestra.<bundle id>`.

### SDK functionality testing

1. To check in-app when opening:
   - [Read this](https://help.maestra.io/mobile-app-personalization/creating-an-in-app-message).
   - Open app.
2. To check the in-app anywhere in the application:
   - [Read this](https://help.maestra.io/mobile-app-personalization/how-to-display-an-in-app-anywhere-in-the-app).
   - Replace `operationSystemName` in `showInAppWithExecuteSyncOperation` and `showInAppWithExecuteAsyncOperation` in MainViewModel.
   - Click to the button `Show in-app` opposite the selected operation.
3. To check push notifications:
   - [Read this](https://developers.maestra.io/docs/checking-your-mobile-push-notifications-for-correct-work)
   - Send a notification from your account.
4. To check rich notifications:
   - [Read this](https://developers.maestra.io/docs/checking-your-mobile-push-notifications-for-correct-work)
   - Send a notification from your account.

### Additionally
- Currently the In-App only comes once per session.
- There are comments and links in the ExampleApp code that can help you.
