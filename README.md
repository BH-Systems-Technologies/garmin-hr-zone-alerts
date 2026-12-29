# HR Zone Alerts

A Garmin data field that shows your heart rate zone and buzzes when you cross into a new one.

I wanted to know when I'd drifted out of my zone without staring at my wrist.

| During a step | Last 15 seconds of a step |
|---|---|
| <img src="docs/running.png" width="300" alt="Zone 4 for 1:06:53, heart rate 158, pace 10:44, segment heart rate 158, 0:26 left in the run step"> | <img src="docs/next-step.png" width="300" alt="The same screen with 0:08 left, showing that a 10:00 cool down is next"> |

*Pictures are from Garmin's simulator, with made-up numbers.*

## What's on the screen

- Your heart rate, with all 5 zones around the edge and a dot where you are
- The lowest and highest heart rate of the zone you're in
- How long you've spent in that zone
- 2 numbers you can pick yourself
- The current workout step and what's left of it
- The next step, once there are 15 seconds left

Outside a workout, the bottom shows your current lap.

## How the buzzes work

| You move | You feel |
|---|---|
| Up a zone | 2 short buzzes |
| Down a zone | 1 long buzz |

To stop it buzzing over and over at the edge of a zone, you have to be at least 2 bpm past the line for 3 seconds. It only buzzes while your activity is running.

The zones come from your watch, so you don't enter them again. If you've set separate running zones, it uses those when you're running.

## What I've tested

I use it on a Forerunner 265. It also builds for the Forerunner 265S, but I haven't tried it on a real one.

The screen has been checked during an activity on the watch. The buzz rules pass their tests, but I haven't felt them on a full run yet.

## Install

Ready-made downloads are coming soon. For now, you'll need to build it.

1. [Build the file](#build-it-yourself) for your watch:
   - Forerunner 265: `HRZoneAlerts-fr265.prg`
   - Forerunner 265S: `HRZoneAlerts-fr265s.prg`
2. Plug the watch into your computer.
3. Copy the file into the watch's `GARMIN/Apps` folder. On a Mac you'll likely need a file transfer app that can open the watch, like OpenMTP.
4. Unplug the watch.

## Add it to a run

1. On the watch, open **Run** or **Treadmill**, then open that activity's settings.
2. Go to **Data Screens** and add a new screen.
3. Pick the layout with 1 field. That's the full view in the pictures.
4. For the field, choose **Connect IQ**, then **HR Zone Alerts**.

It works in smaller layouts too. Half of the screen still gets your 2 numbers. Anything smaller shows just your heart rate and zone.

Menu names can be a little different depending on your watch's software.

## Pick your 2 numbers

Open the field's settings on the watch and choose **Left number** or **Right number**. You can pick from:

- **Heart rate:** average, segment average, max
- **Pace:** current, average, segment average
- **Distance:** total, segment
- **Other:** time, cadence, calories

Heart rate numbers take the color of the zone they're in. A segment is the workout step you're on, or your current lap if you're not doing a workout.

## Build it yourself

You'll need the [Connect IQ SDK](https://developer.garmin.com/connect-iq/sdk/), the files for your watch from its SDK Manager, and a [developer key](https://developer.garmin.com/connect-iq/connect-iq-basics/getting-started/).

```bash
mkdir -p bin
monkeyc -f monkey.jungle -d fr265 -y /path/to/developer_key.der -o bin/HRZoneAlerts-fr265.prg -r -w
```

To run the tests, open the simulator first:

```bash
monkeyc -f monkey.jungle -d fr265 -y /path/to/developer_key.der -o bin/test.prg -t -w
monkeydo bin/test.prg fr265 -t
```

Keep your developer key private. The `.gitignore` already leaves it out.

To try another round watch, add its ID to `manifest.xml` and build with that ID. The layout scales with the screen, but I've only checked these 2.

## License

[AGPL-3.0](LICENSE). You can use, change and share it. If you share a changed version, or let people use one over a network, you have to share your source code under the same license.

This project isn't connected to Garmin. Garmin and Forerunner are Garmin's trademarks.
