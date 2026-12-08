# Home screen widgets

## Android

Add the **Departures** widget of Bus Table to the home screen and choose one of
your saved stops, then its lines. Ticked at first are the lines of the stop's
filter in the app; leave them like that and the widget follows the app, or tick
others to give this widget its own (all or nothing ticked shows every line;
there are buttons to select and deselect all). The list has the lines of the
filter and those departing at the moment.

- Tap ↻ to load now, or anywhere else to open the app. To change the stop or the
  lines, long-press the widget and reconfigure it (Android 12 and later), or
  remove and add it.
- While the screen is on it reloads about every ten minutes, and Android decides
  the exact moment. Departures that have left are removed in between.
- Times are clock times; `~` marks timetable times without live data.

## iOS

Needs iOS 17. Add the **Departures** widget of Bus Table, then edit the widget to
choose the stop and, if wanted, lines of its own; with none chosen it follows the
stop's filter in the app. After changing the stop, choose the lines again. iOS decides how often a widget may reload, usually far less
often than every ten minutes under heavy use; departures that have left are
removed in between.

The app and the widget share the stops and accounts through a Keychain app
group, which only works in a signed build with that group. An app group belongs
to one developer account, so to sign with your own, configure with your own
names and let Xcode register them:

```sh
cmake -S app -B build/ios -G Xcode ... \
    -DBUSTABLE_BUNDLE_ID=com.example.bustable \
    -DBUSTABLE_APP_GROUP=group.com.example.bustable
```

The unsigned IPA from CI contains the widget. A tool that signs it has to sign
the extension too and keep the app group, or the widget finds no stops.

## Sailfish OS

The app's cover shows the departures of a stop, with buttons to reload and to
move to the next saved stop.

## How it works

The widgets do not start Qt. [tools/bundle.py](../tools/bundle.py) joins
[core/widget.js](../core/widget.js) and the drivers into one script, which runs
in a hidden WebView on Android and in JavaScriptCore on iOS. Native code makes
the requests, with the same rules as the app. So a driver works in the widgets
without changes. The code is in
[app/android/src/](../app/android/src/io/github/van_ess0/bustable/widget) and
[app/ios/widget/](../app/ios/widget).
