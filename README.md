<img src="https://static2.klipy.com/ii/f2418c18bcce1850365b13c6a1a83808/02/60/NeKScspoipFxBy.gif" width="200" height="200">


⚠️WARNING: THIS REPO IS ENTIRELY VIBE-CODED⚠️

KDE Plasma 6 widget to sync a gif to playing media using mpris

**Install the widget locally** using `kpackagetool6`:
```bash
kpackagetool6 --type Plasma/Applet --install ./org.kde.plasma.bpmgif

```

**Calibrating the GIF**:
* Count how many beats occur in one loop of your GIF, measure the loop duration in seconds, and calculate:

$$\text{GIF Native BPM} = \frac{\text{Beats per Loop}}{\text{Loop Duration (seconds)}} \times 60$$


* Enter that number into **GIF Native BPM** in the widget's settings so the animation's visual beat lands cleanly on the music's downbeat.