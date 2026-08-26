# Data Communication Error Analyzer — GNU Octave Port

This package contains the original communication algorithms plus a GNU Octave-compatible GUI port.

## Run in GNU Octave

1. Extract the ZIP.
2. Open GNU Octave.
3. Change the working directory to this project folder.
4. Run:

```octave
DataCommErrorAnalyzer
```

or:

```octave
run_octave
```

## Demonstrate from VS Code with portable Octave

The project includes a portable launcher and a VS Code build task. The simplest portable layout is:

```text
Demo/
	Octave-11.3.0/
	DataCommErrorAnalyzer_Octave_Port/
```

The Octave folder can have a different version name. `Run_DataCommErrorAnalyzer.bat` searches sibling `Octave-*` folders for `mingw64\\bin\\octave-gui.exe` and `bin\\octave-gui.exe`.

If Octave is stored elsewhere, edit `octave-gui-path.txt` in the project folder. Replace `AUTO` with either an absolute executable path or a path relative to the project folder, for example:

```text
..\\Octave-11.3.0\\mingw64\\bin\\octave-gui.exe
```

To run from VS Code, open the project folder, then press `Ctrl+Shift+B` and select `Run DataCommErrorAnalyzer (Octave)` if prompted. You can also use **Terminal > Run Task** and choose the same task. This launches the native GNU Octave GUI and runs `DataCommErrorAnalyzer` in the project directory.

For the Windows fallback, double-click `Run_DataCommErrorAnalyzer.bat` in File Explorer. It uses the same search and path configuration as the VS Code task. If no executable is found, it prints the expected configuration file and exits without changing the project.

## GUI port

The original `DataCommErrorAnalyzerApp.m` was a MATLAB App Designer application and depends on MATLAB-specific classes such as `matlab.apps.AppBase`, `uigridlayout`, `uidropdown`, `uibutton`, `uilamp`, and `uiaxes`.

The replacement `DataCommErrorAnalyzer.m` uses the classic figure/UI API (`figure`, `uipanel`, `uicontrol`, and `axes`) so it can run under GNU Octave. The layout, controls, workflow, color-coded bit rows, error injection, Hamming correction status, and performance chart are reproduced as closely as practical with Octave's UI system.

The original MATLAB App Designer source is preserved at:

`matlab_original/DataCommErrorAnalyzerApp.m`

## Project functions

- `vrcEncode.m`, `vrcCheck.m`
- `mod2div.m`
- `crcGenerator.m`, `crcEncode.m`, `crcCheck.m`
- `hammingEncode.m`, `hammingDecode.m`
- `hammingEncodeSECDED.m`, `hammingDecodeSECDED.m`
- `demo_case_study.m`

The algorithm files were intentionally kept unchanged from the supplied project so that the port changes the GUI layer rather than changing the project's core implementation.

## Notes

The new GUI is functionally equivalent to the original App Designer dashboard, but MATLAB and GNU Octave use different UI toolkits, so exact pixel-level rendering, fonts, and control styling may vary between systems.

I could not execute an Octave runtime test in the build environment because GNU Octave is not installed there. The port was written against GNU Octave's documented classic GUI APIs.
