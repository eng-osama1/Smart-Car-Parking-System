# ParkIQ: Flutter app for the Smart Car Parking System

An Android app that shows the parking system's live data. The Raspberry Pi Pico W reads RFID cards and updates Firebase Realtime Database, and the app reads the same database.

## Features

- **Parking:** the cars parked now and their slot numbers, updated live
- **Data:** all users with their bill, subscription date, expiry date and time
- **Analytics:** total revenue, highest and average bill, with bar and pie charts
- **Alerts:** a phone notification when 75% of the parking time is used, and another when it ends
- **Settings:** light and dark mode, saved on the phone

Alerts are local notifications. The app checks parking times every 30 seconds while it is running.

## Built with

Flutter, Dart, Firebase Realtime Database, fl_chart, flutter_local_notifications, shared_preferences

## Run it

The Firebase settings are not included, so you need your own Firebase project.

1. Create a Firebase project with a Realtime Database.
2. Add an Android app with the package name `com.example.flutter_application_1`.
3. Download `google-services.json` and put it in `android/app/`. The file `google-services.json.example` shows the format.
4. Run:

```
flutter pub get
flutter run
```

## Database format

The app reads the `Users` node:

```json
{
  "Users": {
    "CARD_ID": {
      "Name": "Test User",
      "isParking": true,
      "parking_index": 0,
      "bill": 5000,
      "date_of_subscribe": "2026.01.01",
      "expire_date": "2026.02.01",
      "time_stamp": "2026-01-01 10:00:00",
      "time_of_subscribe": 60
    }
  }
}
```

In the app, `time_of_subscribe` is the allowed parking time in minutes. For the alerts, add an index on `isParking` in your database rules.

**Known limit:** the Pico code in this repository saves `time_stamp` as a time only, such as `10.30.0`, and counts `time_of_subscribe` in seconds. The alerts need the full format shown above, so they skip entries saved by that version. The other screens do not use `time_stamp`.

## Code

| Path | What it does |
|---|---|
| `lib/main.dart` | Starts Firebase and the alerts, and sets the themes |
| `lib/main_navigator/screens/` | The four screens |
| `lib/services/parking_alert_service.dart` | Checks parking times and sends alerts |
