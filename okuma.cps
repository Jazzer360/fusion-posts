/**
  Copyright (C) 2012-2026 by Autodesk, Inc.
  All rights reserved.

  OKUMA post processor configuration.

  $Revision: 44220 2b98af3e523dc041217e3860e4ea3f1fe5d949f9 $
  $Date: 2026-04-01 17:40:42 $

  FORKID {2F9AB8A9-6D4F-4087-81B1-3E14AE260F81}
*/

///////////////////////////////////////////////////////////////////////////////////////////////////////////////
//                        MANUAL NC COMMANDS
//
// The following ACTION commands are supported by this post.
//
//     spindleLoadMonitor:load        - Changes Spindle Load Monitoring value from default set in property 'Spindle load monitoring value'
//                                      Will be reset to default property value at the end of the section.
//
///////////////////////////////////////////////////////////////////////////////////////////////////////////////

description = "OKUMA";
vendor = "OKUMA";
vendorUrl = "http://www.okuma.com";
legal = "Copyright (C) 2012-2026 by Autodesk, Inc.";
certificationLevel = 2;
minimumRevision = 45991;

longDescription = "Milling post for OKUMA. Select 3+2 machining style (CALL OO88, G605) using the 'Tilted work plane method' property.";

extension = "MIN";
setCodePage("ascii");

capabilities = CAPABILITY_MILLING | CAPABILITY_MACHINE_SIMULATION;
tolerance = spatial(0.0001, IN);
if (typeof revision == "number" && typeof supportedFeatures != "undefined") {
  supportedFeatures |= revision >= 50328 ? FEATURE_MACHINE_ROTARY_ANGLES : 0;
}

minimumChordLength = spatial(0.25, MM);
minimumCircularRadius = spatial(0.01, MM);
maximumCircularRadius = spatial(1000, MM);
minimumCircularSweep = toRad(0.01);
maximumCircularSweep = toRad(180);
allowHelicalMoves = true;
allowedCircularPlanes = 1 << PLANE_XY; // allow XY plane only

highFeedMapping = HIGH_FEED_NO_MAPPING; // must be set if axes are not synchronized
highFeedrate = (unit == MM) ? 5000 : 200;
allowFeedPerRevolutionDrilling = FPRAll;
probeMultipleFeatures = true;

// CUSTOM: post property groups with display titles, descriptions, and ordering.
// Without this block, Fusion falls back to alphabetical groups labeled by the
// raw key (e.g. "homePositions", "multiAxis") rather than the readable titles
// here. If the running Fusion version doesn't honor groupDefinitions, the
// properties still work -- only the sidebar grouping is affected.
groupDefinitions = {
  // CUSTOM: program zero labels -- shown first so they're easy to fill in per-job.
  programZero: {
    title      : "Program Zero",
    description: "Labels describing the X, Y, and Z axis zero points. Printed in the program header for quick reference at the control.",
    order      : 0
  },
  machine: {
    title      : "Machine Configuration",
    description: "Physical capabilities of the machine: rotary table axis, chip conveyor. Usually set once per machine.",
    order      : 1
  },
  homePositions: {
    title      : "Home & Retract Positions",
    description: "Retract method, optional clearance-height WCS transitions, XY-home behavior on indexing, and secondary-home (G30 P<n>) options for program stops and program end.",
    order      : 2
  },
  tool: {
    title      : "Tool & Spindle",
    description: "Tool change behavior, length/diameter offset codes, tool-life and spindle-load monitoring, and spindle-stop dwell.",
    order      : 3
  },
  cycles: {
    title      : "Cycles & Smoothing",
    description: "Tapping cycle selection and High-Cut / superNURBS contouring smoothing.",
    order      : 4
  },
  multiAxis: {
    title      : "Multi-Axis",
    description: "Tilted work plane method, rotary direction/clamp codes, multi-axis indexing, and 5-axis controls (CAS, TPOC, ball-end-mill center).",
    order      : 5
  },
  tombstone: {
    title      : "Tombstone & Pattern Reuse",
    description: "Rotary-tombstone WCS spacing/offset and multi-WCS pattern subprogram reuse.",
    order      : 6
  },
  // CUSTOM: APC (automatic pallet changer) operating modes.
  pallets: {
    title      : "Pallet Changing (APC)",
    description: "2-pallet APC operating mode: single-pallet load/unload or continuous lights-out cycling with incremented work offsets.",
    order      : 7
  },
  probing: {
    title      : "Probing",
    description: "Probing macro selection (Renishaw O9901 vs stock Okuma) and inspection results-file behavior.",
    order      : 8
  },
  programBehavior: {
    title      : "Program Behavior",
    description: "Optional stops and subroutine-style program output.",
    order      : 9
  },
  // CUSTOM: per-feature block-skip ("/") toggles. Each property in this group
  // makes a particular block of output optional by prefixing it with a slash so
  // the operator can include/skip it at the control's block-skip switch
  // (e.g. attended vs unattended running).
  blockSkip: {
    title      : "Block Skip (Optional Blocks)",
    description: "Prefix selected blocks with a slash (/) so they can be toggled on/off at the control's block-skip switch. Useful for code that should run during attended operation but be skippable when running unattended.",
    order      : 10
  },
  output: {
    title      : "Program Output & Formatting",
    description: "Sequence numbers, word spacing, and operation notes.",
    order      : 11
  }
};

// user-defined properties
properties = {
  // ---- Machine Configuration ----
  rotaryTableAxis: {
    title      : "Rotary table axis",
    description: "Select rotary table axis. Check the table direction on the machine and use the (Reversed) selection if the table is moving in the opposite direction.",
    group      : "machine",
    type       : "enum",
    values     : [
      {title:"No rotary", id:"none"},
      {title:"X", id:"x"},
      {title:"Y", id:"y"},
      {title:"Z", id:"z"},
      {title:"X (Reversed)", id:"-x"},
      {title:"Y (Reversed)", id:"-y"},
      {title:"Z (Reversed)", id:"-z"},
      {title:"5 Axis", id:"5axis"}
    ],
    value: "none",
    scope: "post"
  },
  useChipConveyor: {
    title      : "Use chip conveyor",
    description: "Enable/disable usage of the chip conveyor.",
    group      : "machine",
    type       : "boolean",
    value      : false,
    scope      : "post"
  },

  // ---- Home & Retract Positions ----
  safePositionMethod: {
    title      : "Safe Retracts",
    description: "Select your desired retract option. 'Clearance Height' retracts to the operation clearance height.",
    group      : "homePositions",
    type       : "enum",
    values     : [
      {title:"Clearance Height", id:"clearanceHeight"},
      {title:"G16", id:"G16"},
      {title:"G0", id:"G0"}
    ],
    value: "G0",
    scope: "post"
  },
  forceHomeOnIndexing: {
    title      : "Force XY home position on indexing",
    description: "Move XY to their home positions on multi-axis indexing.",
    group      : "homePositions",
    type       : "boolean",
    value      : false,
    scope      : "post"
  },
  // CUSTOM: clearance-height WCS changes. Optionally stay at the programmed
  // clearance height for a pure WCS change. This assumes every participating
  // work offset has the same Z-zero.
  useClearanceHeightBetweenWCS: {
    title      : "Use clearance height between WCS offsets",
    description: "UNSAFE unless every WCS has the same Z-zero and the programmed clearance height clears all parts and fixtures. When enabled, a same-tool transition that only changes the work offset keeps tool length compensation active and uses the Fusion operation clearance height instead of fully retracting. Tool changes, work-plane/rotary changes, simultaneous multi-axis/TCP transitions, and smoothing changes still fully retract.",
    group      : "homePositions",
    type       : "boolean",
    value      : false,
    scope      : "post"
  },
  // CUSTOM: optional G30 P<n> return to a secondary reference point at program end.
  gotoSecondaryHomeAtEnd: {
    title      : "Go to secondary home at program end",
    description: "If enabled, outputs 'G30 P<n>' at the end of the program to send the machine to a secondary reference point. The reference point number is set by 'Secondary home position number'.",
    group      : "homePositions",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  // CUSTOM: optional G30 P<n> before every M00 program stop.
  gotoSecondaryHomeAtStop: {
    title      : "Go to secondary home before program stop",
    description: "If enabled, outputs 'G30 P<n>' immediately before each M00 program stop. The reference point number is set by 'Secondary home position number'.",
    group      : "homePositions",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  secondaryHomePositionNumber: {
    title      : "Secondary home position number",
    description: "The P-number used in the 'G30 P<n>' return-to-reference-point block emitted at program end. Only used when 'Go to secondary home at program end' is enabled. Valid range depends on machine configuration (typically 1-9).",
    group      : "homePositions",
    type       : "integer",
    value      : 5,
    range      : [1, 9],
    scope      : ["post", "machine"]
  },

  // ---- Tool & Spindle ----
  preloadTool: {
    title      : "Preload tool",
    description: "Preloads the next tool at a tool change (if any).",
    group      : "tool",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  safeToolChange: {
    title      : "Safe tool change method",
    description: "How to perform safe tool changes (always on). 'Conditional' emits inline VTLCN/VTLNN checks that skip the M6 when the tool is already in the spindle or staged. 'G116 macro' calls the machine's G116 T<tool> Q<next> tool-change macro instead.",
    group      : "tool",
    type       : "enum",
    values     : [
      {title:"Conditional (VTLCN/VTLNN)", id:"conditional"},
      {title:"G116 macro", id:"g116"}
    ],
    value      : "conditional",
    scope      : ["post", "machine"]
  },
  offsetCode: {
    title      : "Tool length/diameter offset code",
    description: "Select the output preference for tool length and diameter compensation codes. 'Tool offset' will use the offset numbers associated with the tool.",
    group      : "tool",
    type       : "enum",
    values     : [
      {title:"Tool offset", id:"toolOffset"},
      {title:"HA", id:"A"},
      {title:"HC", id:"C"}
    ],
    value: "A",
    scope: "post"
  },
  toolLifeMonitor: {
    title      : "Enable tool life monitoring",
    description: "Adds subprograms to monitor tool life.",
    group      : "tool",
    type       : "boolean",
    value      : false,
    scope      : "post"
  },
  loadMonitorVal: {
    title      : "Spindle load monitoring value",
    description: "Set a value here to turn on the spindle load monitoring. The Manual NC Action command 'spindleLoadMonitor' can be used to change it on an operation basis.",
    group      : "tool",
    type       : "integer",
    value      : 0,
    scope      : "post"
  },
  dwellAfterStop: {
    title      : "Dwell time after stop",
    description: "Specifies the time in seconds to dwell after a stop.",
    group      : "tool",
    type       : "number",
    value      : 0,
    scope      : "post"
  },
  // CUSTOM: G118 tool break check Z height - see writeBreakControl().
  breakControlZ: {
    title      : "Tool break check Z height",
    description: "Z value used for the G118 tool break check, output for tools with 'break control' enabled.",
    group      : "tool",
    type       : "number",
    value      : 0.005,
    scope      : "post"
  },
  // CUSTOM: machine max spindle RPM - caps spindle speed and scales G94 feedrates
  maximumSpindleRPM: {
    title      : "Maximum spindle RPM",
    description: "Caps the spindle speed to this value for all operations. G94 feedrates are scaled proportionally to maintain the same feed per tooth. Set to 0 to disable.",
    group      : "tool",
    type       : "integer",
    value      : 0,
    scope      : ["post", "machine"]
  },
  // CUSTOM: M300 cycle-time reduction - spindle spins up while the tool rapids to the start.
  useM300: {
    title      : "Spin up during positioning (M300)",
    description: "Adds M300 to the spindle-start block so the program rapids to the operation start without waiting for the spindle to reach speed, then re-issues the M3/M4 just before cutting to wait for it. Requires the machine's cycle-time reduction option.",
    group      : "tool",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  // ---- Cycles & Smoothing ----
  useG284: {
    title      : "Use G284",
    description: "Use G284 instead of G84 for tapping cycles.",
    group      : "cycles",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  // CUSTOM: use rapid traverse for the intermediate break-through retract.
  rapidBreakThroughRetract: {
    title      : "Rapid break-through retract",
    description: "When enabled, retracts from the bottom of a break-through drilling cycle to the retract plane use G0 instead of the cycle retract feedrate.",
    group      : "cycles",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  useSmoothing: {
    title      : "High-Cut mode",
    description: "Select the High-cut contouring mode.",
    group      : "cycles",
    type       : "enum",
    values     : [
      {title:"Off", id:"-1"},
      {title:"Automatic", id:"9999"},
      {title:"High Quality", id:"0"},
      {title:"Standard", id:"1"},
      {title:"High Speed", id:"2"}
    ],
    value: "-1",
    scope: "post"
  },
  useSmoothingNURBS: {
    title      : "Enable superNURBS smoothing",
    description: "Enable to output smoothing blocks using the expanded superNURBS capabilities.",
    group      : "cycles",
    type       : "boolean",
    value      : false,
    scope      : "post"
  },
  useParametricFeed: {
    title      : "Parametric feed",
    description: "Specifies that the feedrates should be output using parameters.",
    group      : "cycles",
    type       : "boolean",
    value      : false,
    scope      : "post"
  },

  // ---- Multi-Axis ----
  useTableDirectionCodes: {
    title      : "Use table direction codes",
    description: "If enabled, M15/M16 are used to specify table rotation direction. This property should only be enabled when the rotary axis moves on a rotary scale (has a defined range).",
    group      : "multiAxis",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  tiltedWorkPlaneMethod: {
    title      : "Tilted work plane method",
    description: "Select the desired tilted work plane method for 3+2 operations. 'None' positions the rotary axes.",
    group      : "multiAxis",
    type       : "enum",
    values     : [
      {title:"Using rotary axes", id:"none"},
      {title:"Fixture offset function - OO88", id:"OO88"},
      {title:"Dynamic fixture offset - G605", id:"G605"}
    ],
    value: "OO88",
    scope: "post"
  },
  fixtureOffsetWCS: {
    title      : "Fixture offset WCS",
    description: "The fixture offset number to use for tilted work planes when 'Tilted work plane method' is enabled.",
    group      : "multiAxis",
    type       : "integer",
    value      : 100,
    range      : [1, 200],
    scope      : "post"
  },
  rotaryOffsetWCS: {
    title      : "Rotary offset WCS",
    description: "The offset number to use for the tilted work plane rotary axes when 'Tilted work plane method' is enabled. This property is only used for Dynamic Fixture Offsets. A value of 0 disables the output of the Roffset code.",
    group      : "multiAxis",
    type       : "integer",
    value      : 0,
    range      : [0, 8],
    scope      : "post"
  },
  useClampCodes: {
    title      : "Use clamp codes",
    description: "Specifies whether clamp codes for rotary axes should be output.",
    group      : "multiAxis",
    type       : "boolean",
    value      : false,
    scope      : "post"
  },
  centerPointOutput: {
    title      : "Output coordinates at center of ball end mill",
    description: "Enable to output the coordinates at the center of a ball end mill during multi-axis moves.",
    group      : "multiAxis",
    type       : "boolean",
    value      : false,
    scope      : "post"
  },
  useCAS: {
    title      : "Enable Collision Avoidance System",
    description: "Use M-codes to switch off CAS before 5-axis toolpaths.",
    group      : "multiAxis",
    type       : "boolean",
    value      : false,
    scope      : "post"
  },
  useTPOC: {
    title      : "Enable Tool Posture Offset Control",
    description: "Use G445 to enable Tool Posture Offset Control before 5-axis toolpaths.",
    group      : "multiAxis",
    type       : "boolean",
    value      : false,
    scope      : "post"
  },

  // ---- Tombstone & Pattern Reuse ----
  // CUSTOM: tombstone rotary WCS spacing - adds (rank * spacing) deg to the rotary
  // table axis for each unique work offset in the program (useful for a multi-WCS
  // tombstone setup where each face is at a fixed rotary index).
  tombstoneRotarySpacing: {
    title      : "Tombstone rotary WCS spacing (deg)",
    description: "When non-zero, the rotary table axis is offset by (WCS rank * spacing) degrees, where WCS rank is the section's position (0-based) among all unique work offsets used in the program, sorted in ascending numeric order. Intended for a multi-WCS setup mounted on a rotary tombstone (e.g. 90 deg for a 4-sided tombstone). Validated so that (count - 1) * spacing stays below 360 deg. Set to 0 to disable.",
    group      : "tombstone",
    type       : "number",
    value      : 90,
    range      : [0, 360],
    scope      : "post"
  },
  // CUSTOM: tombstone rotary initial offset - added to every rotary command so a
  // program can run on a station that is not at B0 (e.g. when several programs
  // share a tombstone and each one starts at its own face).
  tombstoneRotaryInitial: {
    title      : "Tombstone rotary initial offset (deg)",
    description: "Adds a fixed offset (in degrees) to every rotary table axis command, on top of the per-WCS spacing. Use this when the program runs on a station whose home rotary position is not B0 (e.g. a tombstone shared with other programs). Wraps into [0, 360 deg).",
    group      : "tombstone",
    type       : "number",
    value      : 0,
    range      : [0, 360],
    scope      : "post"
  },
  // CUSTOM: reuse multi-WCS subprograms - when on, sections that share a Fusion
  // pattern ID (i.e. copies generated by the "Use Multiple WCS Offsets" option)
  // are treated as a single reusable pattern subprogram emitted in incremental
  // (G91) mode. Bypasses the default world-frame bounding-box check that fails
  // for rotary-tombstone clones. Requires "Use subroutines" to be set to a mode
  // that includes Patterns (e.g. "All Operations & Patterns" or "Patterns").
  reuseMultiWCSSubprograms: {
    title      : "Reuse multi-WCS subprograms (G91)",
    description: "When enabled, operations duplicated by Fusion's 'Use Multiple WCS Offsets' option are emitted once as an incremental (G91) pattern subprogram and CALLed from each WCS, instead of one subprogram per WCS instance. Bypasses the default world-frame bounding-box check that fails for rotary-tombstone clones. Requires the 'Use subroutines' property to be set to a mode that includes Patterns. Skipped for simultaneous multi-axis or TCP operations.",
    group      : "tombstone",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },

  // ---- Pallet Changing (APC) ----
  // CUSTOM: 2-pallet automatic pallet changer (APC) operating mode. M60 swaps the
  // machining pallet with the load-station pallet; VPLTK reads which pallet (1 or 2)
  // is currently in the machine.
  palletMode: {
    title      : "Pallet operating mode",
    description: "APC operating mode. 'No Pallets' outputs the program unchanged. 'Single Pallet' loads the specified pallet at start (skipping the M60 swap if it is already in the machine) and swaps it out at program end. 'Continuous' machines the loaded pallet, swaps, machines the other pallet with work offsets incremented by the unique-WCS count, swaps back, and loops forever with a GOTO. The other pallet settings only take effect when this is not 'No Pallets'.",
    group      : "pallets",
    type       : "enum",
    values     : [
      {title:"No Pallets", id:"none"},
      {title:"Single Pallet", id:"single"},
      {title:"Continuous", id:"continuous"}
    ],
    value      : "none",
    scope      : "post"
  },
  palletStartSource: {
    title      : "Starting pallet source",
    description: "How 'Starting pallet value' is interpreted. 'Pallet number' treats it as a literal pallet number (1 or 2). 'Common variable' treats it as a user common-variable index, so the post compares against VC<value> and the operator can drive the starting pallet from the control.",
    group      : "pallets",
    type       : "enum",
    values     : [
      {title:"Pallet number", id:"pallet"},
      {title:"Common variable", id:"variable"}
    ],
    value      : "pallet",
    scope      : "post"
  },
  palletStartValue: {
    title      : "Starting pallet value",
    description: "The pallet to load/verify at program start. When 'Starting pallet source' is 'Pallet number' this is the literal pallet (1 or 2); when it is 'Common variable' this is the VC index whose value (set at the control) holds the pallet number. Used by both Single Pallet and Continuous modes.",
    group      : "pallets",
    type       : "integer",
    value      : 1,
    range      : [1, 200],
    scope      : "post"
  },
  palletLoopLabel: {
    title      : "Continuous loop label",
    description: "The label used for the Continuous-mode loop target, emitted as N<label> (e.g. NSTART) and jumped to with GOTO. May be alphanumeric, up to 5 characters (excluding the N prefix). An alphanumeric label avoids any collision with numeric sequence numbers.",
    group      : "pallets",
    type       : "string",
    value      : "START",
    scope      : "post"
  },

  // ---- Probing ----
  // CUSTOM: Renishaw Inspection Plus macros (O9901 family) for our probing system.
  useRenishawProbing: {
    title      : "Use Renishaw O9901 probing macros",
    description: "If enabled, supported probing cycles are emitted as 'CALL O9901 PM=<mode> ...' calls for the Renishaw probing system, instead of the default Autodesk Okuma probing macros.",
    group      : "probing",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  singleResultsFile: {
    title      : "Create single results file",
    description: "Set to false if you want to store the measurement results for each probe / inspection toolpath in a separate file.",
    group      : "probing",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },

  // ---- Program Behavior ----
  optionalStop: {
    title      : "Optional stop",
    description: "Outputs optional stop code during when necessary in the code.",
    group      : "programBehavior",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  // CUSTOM: emit the toolpath as a callable subroutine plus a separate main program.
  // Fusion's primary (.MIN) output becomes a tiny MAIN program - "O<main> / CALL
  // O<program> / M2" - while the actual toolpath (ending RTS) is written by the post
  // to a companion "O<program>.<subroutineExtension>" file (default .SSB). This
  // sidesteps the extension limitation (Fusion fixes the primary extension at script
  // load and won't change it from a property), so no file needs hand-renaming: the
  // main is correctly .MIN and the subprogram is correctly .SSB.
  outputAsSubroutine: {
    title      : "Output as subroutine (+ main program)",
    description: "When enabled, the toolpath is emitted as a subroutine (ending RTS) written to a companion 'O<program>.<extension>' file (default .SSB), and Fusion's primary .MIN output becomes a small main program that does 'CALL O<program>' then M2. Set the main program's number with 'Subroutine main program number' and the companion extension with 'Subroutine file extension'. Incompatible with Continuous pallet mode.",
    group      : "programBehavior",
    type       : "boolean",
    value      : false,
    scope      : "post"
  },
  // CUSTOM: O-number/name for the generated main program (must differ from the
  // toolpath program name, which becomes the subprogram). Okuma rules: 1-4
  // alphanumeric characters. Only used when 'Output as subroutine' is enabled.
  subroutineMainNumber: {
    title      : "Subroutine main program number",
    description: "The O-number/name for the generated main program (the one that CALLs the toolpath subprogram). Must be 1-4 alphanumeric characters and different from the toolpath program name. Only used when 'Output as subroutine' is enabled.",
    group      : "programBehavior",
    type       : "string",
    value      : "1",
    scope      : "post"
  },
  // CUSTOM: file extension for the companion subprogram file written by the post.
  subroutineExtension: {
    title      : "Subroutine file extension",
    description: "File extension (without the dot) for the companion subprogram file the post writes when 'Output as subroutine' is enabled. Defaults to SSB.",
    group      : "programBehavior",
    type       : "string",
    value      : "SSB",
    scope      : "post"
  },
  useSubroutines: {
    title      : "Use subroutines",
    description: "Select your desired subroutine option. 'All Operations' creates subroutines per each operation, 'Cycles' creates subroutines for cycle operations on same holes, and 'Patterns' creates subroutines for patterned operations.",
    group      : "programBehavior",
    type       : "enum",
    values     : [
      {title:"No", id:"none"},
      {title:"All Operations", id:"allOperations"},
      {title:"All Operations & Patterns", id:"allPatterns"},
      {title:"Cycles", id:"cycles"},
      {title:"Operations, Patterns, Cycles", id:"all"},
      {title:"Patterns", id:"patterns"}
    ],
    value: "allPatterns",
    scope: "post"
  },
  useFilesForSubprograms: {
    title      : "Use files for subroutines",
    description: "If enabled, subroutines will be saved as individual files.",
    group      : "programBehavior",
    type       : "boolean",
    value      : false,
    scope      : "post"
  },

  // ---- Program Output & Formatting ----
  showSequenceNumbers: {
    title      : "Use sequence numbers",
    description: "'Yes' outputs sequence numbers on each block, 'Only on tool change' outputs sequence numbers on tool change blocks only, and 'No' disables the output of sequence numbers.",
    group      : "output",
    type       : "enum",
    values     : [
      {title:"Yes", id:"true"},
      {title:"No", id:"false"},
      {title:"Only on tool change", id:"toolChange"}
    ],
    value: "true",
    scope: "post"
  },
  sequenceNumberStart: {
    title      : "Start sequence number",
    description: "The number at which to start the sequence numbers.",
    group      : "output",
    type       : "integer",
    value      : 1,
    scope      : "post"
  },
  sequenceNumberIncrement: {
    title      : "Sequence number increment",
    description: "The amount by which the sequence number is incremented by in each block.",
    group      : "output",
    type       : "integer",
    value      : 1,
    scope      : "post"
  },
  separateWordsWithSpace: {
    title      : "Separate words with space",
    description: "Adds spaces between words if 'yes' is selected.",
    group      : "output",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  showNotes: {
    title      : "Show notes",
    description: "Writes operation notes as comments in the outputted code.",
    group      : "output",
    type       : "boolean",
    value      : false,
    scope      : "post"
  },
  writeMachine: {
    title      : "Write machine",
    description: "Output the machine settings in the header of the program.",
    group      : "output",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  writeTools: {
    title      : "Write tool list",
    description: "Output a tool list in the header of the program.",
    group      : "output",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },
  // CUSTOM: when enabled, flood coolant (M8) also fires mist (M125) -- workaround for
  // machines whose coolant plumbing routes mist through the flood circuit.
  floodIncludesMist: {
    title      : "Flood includes mist",
    description: "When enabled, any flood coolant call also outputs M125 (mist). Use when the machine's flood and mist share a circuit.",
    group      : "output",
    type       : "boolean",
    value      : false,
    scope      : ["post", "machine"]
  },
  // CUSTOM: shop joke -- emit one random joke as a header comment. The post engine
  // sandbox blocks all network access, so the actual Gemini Flash call lives in
  // tools/refresh-jokes.ps1. That script rewrites the SHOP_JOKES array in place;
  // do not hand-edit the array -- tweak the prompt in the script instead.
  writeShopJoke: {
    title      : "Write shop joke",
    description: "Print one random joke from the refreshable pool in the program header.",
    group      : "output",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },

  // ---- Block Skip (Optional Blocks) ----
  // CUSTOM: each boolean here makes one feature's output blocks optional by
  // prefixing them with "/" (block skip). To add a new toggle: add a boolean
  // property to the "blockSkip" group and wrap that feature's writeBlock calls
  // in withBlockSkip("<propertyName>", function () { ... }).
  blockSkipBreakControl: {
    title      : "Block-skip tool break checks",
    description: "Prefixes the G118 tool break-check blocks with a slash (/) so they can be toggled with the control's block-skip switch. Useful to run break checks during attended operation and skip them when running unattended. The break check itself is still enabled per-tool by the tool's 'break control' setting.",
    group      : "blockSkip",
    type       : "boolean",
    value      : true,
    scope      : "post"
  },

  // ---- Program Zero ----
  // CUSTOM: axis-zero location labels -- printed in the header directly below the shop joke.
  // Leave blank to suppress that axis line entirely.
  xZeroLocation: {
    title      : "X zero location",
    description: "Label describing the X-axis zero point (e.g. 'LEFT SIDE OF VISE'). Leave blank to omit.",
    group      : "programZero",
    type       : "string",
    value      : "",
    scope      : "post"
  },
  yZeroLocation: {
    title      : "Y zero location",
    description: "Label describing the Y-axis zero point (e.g. 'FRONT JAW FACE'). Leave blank to omit.",
    group      : "programZero",
    type       : "string",
    value      : "",
    scope      : "post"
  },
  zZeroLocation: {
    title      : "Z zero location",
    description: "Label describing the Z-axis zero point (e.g. 'TOP OF PART'). Leave blank to omit.",
    group      : "programZero",
    type       : "string",
    value      : "",
    scope      : "post"
  }
};

// wcs definiton
wcsDefinitions = {
  useZeroOffset: false,
  wcs          : [
    {name:"Standard", format:"G15 H##", range:[1, 200]},
  ]
};

var gFormat = createFormat({prefix:"G", decimals:0, minDigitsLeft:2});
var mFormat = createFormat({prefix:"M", decimals:0, minDigitsLeft:2});
var hFormat = createFormat({prefix:"H", decimals:0, minDigitsLeft:2});
var offsetFormat = createFormat({decimals:0, minDigitsLeft:2});
var oFormat = createFormat({prefix:"O", decimals:0, minDigitsLeft:4});
var probeWCSFormat = createFormat({decimals:0, type:FORMAT_REAL});

var xyzFormat = createFormat({decimals:(unit == MM ? 3 : 4), type:FORMAT_REAL});
var abcFormat = createFormat({decimals:4, type:FORMAT_REAL, scale:DEG});
var feedFormat = createFormat({decimals:(unit == MM ? 2 : 3)});
var inverseTimeFormat = createFormat({decimals:4});
var pitchFormat = createFormat({decimals:(unit == MM ? 3 : 4)});
var toolFormat = createFormat({decimals:0});
var rpmFormat = createFormat({decimals:0});
var secFormat = createFormat({decimals:3, type:FORMAT_REAL}); // seconds - range 0.001-99999.999
var milliFormat = createFormat({decimals:0}); // milliseconds // range 1-99999999
var taperFormat = createFormat({decimals:1, scale:DEG});
var integerFormat = createFormat({decimals:0});

var xOutput = createOutputVariable({onchange:function() {state.retractedX = false;}, prefix:"X"}, xyzFormat);
var yOutput = createOutputVariable({onchange:function() {state.retractedY = false;}, prefix:"Y"}, xyzFormat);
var zOutput = createOutputVariable({onchange:function() {state.retractedZ = false;}, prefix:"Z"}, xyzFormat);
var aOutput = createOutputVariable({prefix:"A"}, abcFormat);
var bOutput = createOutputVariable({prefix:"B"}, abcFormat);
var cOutput = createOutputVariable({prefix:"C"}, abcFormat);
var feedOutput = createOutputVariable({prefix:"F"}, feedFormat);
var sOutput = createOutputVariable({prefix:"S", control:CONTROL_FORCE}, rpmFormat);
var spindleSpeedScale = 1; // ratio of effective/programmed RPM; < 1.0 when capped by maximumSpindleRPM
var sectionFeedMode = FEED_PER_MINUTE; // CUSTOM: feed per rev - tracks the native unit of feeds for the current section; updated by onFeedMode()
var inverseTimeOutput = createOutputVariable({prefix:"F", control:CONTROL_FORCE}, inverseTimeFormat);
var loadMonitorOutput = createOutputVariable({prefix:"VSLDT[1, ", suffix:"]", control:CONTROL_FORCE}, integerFormat);

// circular output
var iOutput = createOutputVariable({prefix:"I", control:CONTROL_NONZERO}, xyzFormat);
var jOutput = createOutputVariable({prefix:"J", control:CONTROL_NONZERO}, xyzFormat);
var kOutput = createOutputVariable({prefix:"K", control:CONTROL_NONZERO}, xyzFormat);

// cycle output
var z71Output = createOutputVariable({prefix:"Z", control:CONTROL_FORCE}, xyzFormat);

// CUSTOM: named G-codes. The post still emits these through the modal output
// variables below (gMotionModal/gPlaneModal/gCycleModal/...), which already
// suppress a code when the machine is already in that state - these names just
// make the call sites read as intent instead of bare numbers. Standard codes are
// named confidently; Okuma-specific cycle codes are noted in the comment.
// (Machine-specific M-codes whose meaning is not yet confirmed - e.g. M53 on the
// cycle lines - are intentionally left as raw numbers until their meaning is known.)
var G = {
  RAPID            : 0,   // G0   rapid traverse
  LINEAR           : 1,   // G1   linear feed
  CW               : 2,   // G2   circular interpolation CW
  CCW              : 3,   // G3   circular interpolation CCW
  COMP_CANCEL      : 40,  // G40  cutter compensation cancel
  COMP_LEFT        : 41,  // G41  cutter compensation left
  COMP_RIGHT       : 42,  // G42  cutter compensation right
  PLANE_XY         : 17,  // G17
  PLANE_ZX         : 18,  // G18
  PLANE_YZ         : 19,  // G19
  ABSOLUTE         : 90,  // G90  absolute positioning
  INCREMENTAL      : 91,  // G91  incremental positioning
  FEED_INVERSE_TIME: 93,  // G93  inverse-time feed
  FEED_PER_MIN     : 94,  // G94  feed per minute
  FEED_PER_REV     : 95,  // G95  feed per revolution
  UNIT_INCH        : 20,  // G20  inch
  UNIT_MM          : 21,  // G21  millimeter
  DWELL            : 4,   // G4   dwell
  WCS_SELECT       : 15,  // G15  work-coordinate-system select (G15 H<n>)
  SMOOTHING_ON     : 131, // G131 High-Cut / superNURBS smoothing on
  SMOOTHING_OFF    : 130, // G130 High-Cut smoothing off
  TPOC_ON          : 445, // G445 Tool Posture Offset Control on
  TPOC_OFF         : 444, // G444 Tool Posture Offset Control off
  CYCLE_CLEARANCE  : 71,  // G71  Okuma canned-cycle Z clearance-plane preamble
  CYCLE_CANCEL     : 80,  // G80  canned cycle cancel
  CYCLE_DRILL      : 81,  // G81  drilling
  CYCLE_COUNTERBORE: 82,  // G82  drilling with dwell
  CYCLE_PECK       : 83,  // G83  peck drilling
  CYCLE_CHIPBREAK  : 73,  // G73  high-speed peck drilling
  CYCLE_TAP_LH     : 74,  // G74  left-hand / reverse tapping
  CYCLE_TAP        : 84,  // G84  tapping
  CYCLE_TAP_SYNC   : 284, // G284 Okuma synchronized tapping (useG284)
  CYCLE_TAP_CHIP   : 282, // G282 Okuma synchronized chip-break tapping (RH)
  CYCLE_TAP_CHIP_LH: 272, // G272 Okuma synchronized chip-break tapping (LH)
  CYCLE_FINE_BORE  : 76,  // G76  fine boring
  CYCLE_REAM       : 85,  // G85  reaming (feed out)
  CYCLE_STOP_BORE  : 86,  // G86  boring, spindle stop at bottom
  CYCLE_BACK_BORE  : 87,  // G87  back boring
  CYCLE_BORE       : 89,  // G89  boring with dwell (feed out)
  RETRACT_INITIAL  : 98,  // G98  return to initial level
  RETRACT_RPLANE   : 99,  // G99  return to R level
  HOME_SECONDARY   : 30   // G30  return to secondary reference point (P<n>)
};

// CUSTOM: named M-codes (same idea as G above). Codes whose meaning is documented
// by the surrounding logic/properties are named here; any that remain raw numbers
// are noted at their call site because their machine meaning isn't yet confirmed.
var M = {
  STOP                  : 0,   // M0   program stop
  OPTIONAL_STOP         : 1,   // M1   optional stop
  END                   : 2,   // M2   program end
  SPINDLE_CW            : 3,   // M3   spindle on, clockwise
  SPINDLE_CCW           : 4,   // M4   spindle on, counterclockwise
  SPINDLE_STOP          : 5,   // M5   spindle stop
  SPINDLE_NO_WAIT       : 300, // M300 cycle-time reduction: don't wait for the M3/M4 spindle-up answer signal (same block as M3/M4)
  TOOL_CHANGE           : 6,   // M6   tool change
  ORIENT_SPINDLE        : 19,  // M19  spindle orientation
  CYCLE_RETURN_SPECIFIED: 53,  // M53  fixed-cycle return to specified (G71) level (group 13, modal)
  CYCLE_RETURN_RPLANE   : 54,  // M54  fixed-cycle return to R level (group 13, modal)
  PALLET_CHANGE         : 60,  // M60  APC pallet swap
  COOLANT_FLOOD         : 8,   // M8   flood coolant
  COOLANT_OFF           : 9,   // M9   coolant off
  COOLANT_AIR           : 12,  // M12  air blast
  COOLANT_THROUGH       : 51,  // M51  through-tool coolant
  COOLANT_MIST          : 125, // M125 mist coolant
  COOLANT_AIR_THROUGH   : 339, // M339 air through tool
  LOAD_MONITOR_OFF      : 142, // M142 spindle load monitoring off
  LOAD_MONITOR_ON       : 143, // M143 spindle load monitoring on
  CHIP_CONVEYOR_OFF     : 278, // M278 chip conveyor off
  CHIP_CONVEYOR_ON      : 279, // M279 chip conveyor on
  CAS_OFF               : 510, // M510 Collision Avoidance System off
  CAS_ON                : 511  // M511 Collision Avoidance System on
};

var gMotionModal = createOutputVariable({}, gFormat); // modal group 1 // G0-G3, ...
var gPlaneModal = createOutputVariable({onchange:function () {gMotionModal.reset();}}, gFormat); // modal group 2 // G17-19
var gAbsIncModal = createOutputVariable({}, gFormat); // modal group 3 // G90-91
var gFeedModeModal = createOutputVariable({}, gFormat); // modal group 5 // G94-95
var gUnitModal = createOutputVariable({}, gFormat); // modal group 6 // G20-21
var gCycleModal = createOutputVariable({}, gFormat); // modal group 9 // G81, ...
var gRetractModal = createOutputVariable({}, gFormat); // modal group 10 // G98-99
var rotaryAxisDirectionModal = createOutputVariable({}, mFormat);
var casModal = createOutputVariable({}, mFormat);
var fourthAxisClamp = createOutputVariable({}, mFormat);
var fifthAxisClamp = createOutputVariable({}, mFormat);
var sixthAxisClamp = createOutputVariable({}, mFormat);

// fixed settings
var fixtureOffsetWCS = 51; // recalculated offset coordinate system number (zero point which is always rewritten in fixture offset function CALL OO88)
var rotaryOffsetWCS = 0; // recalculated offset for rotary axes
// the positions below are used to send the machine to its software limit positions when the 'safePositionMethod' property is set to G0.
var softLimitPositions = {x:(unit == MM ? 9999 : 400), y:(unit == MM ? 9999 : 400), z:(unit == MM ? 9999 : 400)};

// collected state
var loadMonitorVal = 0;

var settings = {
  coolant: {
    // samples:
    // {id: COOLANT_THROUGH_TOOL, on: 88, off: 89}
    // {id: COOLANT_THROUGH_TOOL, on: [8, 88], off: [9, 89]}
    // {id: COOLANT_THROUGH_TOOL, on: "M88 P3 (myComment)", off: "M89"}
    coolants: [
      {id:COOLANT_FLOOD, on:8},
      {id:COOLANT_MIST, on:125},
      {id:COOLANT_THROUGH_TOOL, on:51},
      {id:COOLANT_AIR, on:[12, 339]},
      {id:COOLANT_AIR_THROUGH_TOOL, on:[339]},
      {id:COOLANT_SUCTION},
      {id:COOLANT_FLOOD_MIST, on:[8, 125]},
      {id:COOLANT_FLOOD_THROUGH_TOOL, on:[8, 51]},
      {id:COOLANT_OFF, off:9}
    ],
    singleLineCoolant: false, // specifies to output multiple coolant codes in one line rather than in separate lines
  },
  smoothing: {
    roughing              : 2, // roughing level for smoothing in automatic mode
    semi                  : 2, // semi-roughing level for smoothing in automatic mode
    semifinishing         : 2, // semi-finishing level for smoothing in automatic mode
    finishing             : 1, // finishing level for smoothing in automatic mode
    thresholdRoughing     : toPreciseUnit(0.01, MM), // operations with stock/tolerance above that threshold will use roughing level in automatic mode
    thresholdFinishing    : toPreciseUnit(0.005, MM), // operations with stock/tolerance below that threshold will use finishing level in automatic mode
    thresholdSemiFinishing: toPreciseUnit(0.01, MM), // operations with stock/tolerance above finishing and below threshold roughing that threshold will use semi finishing level in automatic mode

    differenceCriteria: "both", // options: "level", "tolerance", "both". Specifies criteria when output smoothing codes
    autoLevelCriteria : "stock", // use "stock" or "tolerance" to determine levels in automatic mode
    cancelCompensation: false // tool length compensation must be canceled prior to changing the smoothing level
  },
  retract: {
    cancelRotationOnRetracting: false, // specifies that rotations (G11) needs to be canceled prior to retracting
    methodXY                  : undefined, // special condition, overwrite retract behavior per axis
    methodZ                   : undefined, // special condition, overwrite retract behavior per axis
    useZeroValues             : [], // enter property value id(s) for using "0" value instead of machineConfiguration axes home position values (ie G30 Z0)
    homeXY                    : {onIndexing:false, onToolChange:false, onProgramEnd:false} // Specifies when the machine should be homed in X/Y. Sample: onIndexing:{axes:[X, Y], singleLine:false}
  },
  parametricFeeds: {
    firstFeedParameter    : 1, // specifies the initial parameter number to be used for parametric feedrate output
    feedAssignmentVariable: "PF", // specifies the syntax to define a parameter
    feedOutputVariable    : "F=PF" // specifies the syntax to output the feedrate as parameter
  },
  machineAngles: { // refer to https://cam.autodesk.com/posts/reference/classMachineConfiguration.html#a14bcc7550639c482492b4ad05b1580c8
    controllingAxis: ABC,
    type           : PREFER_PREFERENCE,
    options        : ENABLE_ALL
  },
  workPlaneMethod: {
    useTiltedWorkplane    : true, // specifies that tilted workplanes should be used (ie. G68.2, G254, PLANE SPATIAL, CYCLE800), can be overwritten by property
    eulerConvention       : undefined, // specifies the euler convention (ie EULER_XYZ_R), set to undefined to use machine angles for TWP commands ('undefined' requires machine configuration)
    eulerCalculationMethod: "standard", // ('standard' / 'machine') 'machine' adjusts euler angles to match the machines ABC orientation, machine configuration required
    cancelTiltFirst       : false, // cancel tilted workplane prior to WCS (G54-G59) blocks
    forceMultiAxisIndexing: false, // force multi-axis indexing for 3D programs
    optimizeType          : OPTIMIZE_AXIS // can be set to OPTIMIZE_NONE, OPTIMIZE_BOTH, OPTIMIZE_TABLES, OPTIMIZE_HEADS, OPTIMIZE_AXIS. 'undefined' uses legacy rotations
  },
  subprograms: {
    initialSubprogramNumber: 1, // specifies the initial number to be used for subprograms. 'undefined' uses the main program number
    minimumCyclePoints     : 5, // minimum number of points in cycle operation to consider for subprogram
    format                 : oFormat, // the format to use for the subprogam number format
    // objects below also accept strings with "%currentSubprogram" as placeholder. Sample: {files:["%"], embedded:"N" + "%currentSubprogram"}
    files                  : {extension:extension, prefix:undefined}, // specifies the subprogram file extension and the prefix to use for the generated file
    startBlock             : {files:[], embedded:[]}, // specifies the start syntax of a subprogram followed by the subprogram number
    endBlock               : {files:["RTS"], embedded:["RTS"]}, // specifies the command to for the end of a subprogram
    callBlock              : {files:["CALL "], embedded:["CALL "]} // specifies the command for calling a subprogram followed by the subprogram number
  },
  comments: {
    permittedCommentChars: " abcdefghijklmnopqrstuvwxyz0123456789.,=_-:+/*#[]", // letters are not case sensitive, use option 'outputFormat' below. Set to 'undefined' to allow any character
    prefix               : "(", // specifies the prefix for the comment
    suffix               : ")", // specifies the suffix for the comment
    outputFormat         : "ignoreCase", // can be set to "upperCase", "lowerCase" and "ignoreCase". Set to "ignoreCase" to write comments without upper/lower case formatting
    maximumLineLength    : 80 // the maximum number of characters allowed in a line, set to 0 to disable comment output
  },
  probing: {
    macroCall              : "CALL O", // specifies the command to call a macro
    probeAngleMethod       : undefined, // supported options are: OFF, AXIS_ROT, G68 (used for G11). 'undefined' uses automatic selection
    probeAngleVariables    : {x:"#135", y:"#136", z:0, i:0, j:0, k:1, r:"#144", baseParamG54x4:26000, baseParamAxisRot:5200, method:0}, // specifies variables for the angle compensation macros, method 0 = Fanuc, 1 = Haas
    allowIndexingWCSProbing: false // specifies that probe WCS with tool orientation is supported
  },
  maximumSequenceNumber         : 99999999,
  maximumToolDiameterOffset     : 999, // specifies the maximum allowed tool diameter offset number
  allowCancelTCPBeforeRetracting: true, // allows TCP/tool length compensation to be canceled prior retracting. Warning, ensure machine parameters 5006.6(Fanuc)/F114 bit 1(Mazak) are set to prevent axis motion when cancelling compensation.
  polarCycleExpandMode          : 1 // 0=EXPAND_NONE: Does not expand any cycles. 1=EXPAND_TCP: Expands drilling cycles, when TCP is on. 2=EXPAND_NON_TCP: Expands drilling cycles, when TCP is off. 3=EXPAND_ALL: Expands all drilling cycles
};

/**
  Compare a text string to acceptable choices.
  Returns -1 if there is no match.
*/
function parseChoice() {
  for (var i = 1; i < arguments.length; ++i) {
    if (String(arguments[0]).toUpperCase() == String(arguments[i]).toUpperCase()) {
      return i - 1;
    }
  }
  return -1;
}

// Start of machine configuration logic
function defineMachine() {
  var useTCP = true;
  var masterAxis;
  if (getProperty("rotaryTableAxis") != "none") {
    if (receivedMachineConfiguration && machineConfiguration.isMultiAxisConfiguration()) {
      error(localize("You can only select either a machine in the CAM setup or use the properties to define your kinematics."));
    }
    var rotary = parseChoice(getProperty("rotaryTableAxis"), "-Z", "-Y", "-X", "NONE", "X", "Y", "Z", "5AXIS");
    if (rotary < 0) {
      error(localize("Valid rotaryTableAxis values are: None, X, Y, Z, -X, -Y, -Z, 5 Axis"));
    }
    rotary -= 3;
    masterAxis = Math.abs(rotary) - 1;
    if (getProperty("rotaryTableAxis") == "5axis") {
      var aAxis = createAxis({coordinate:0, table:true, axis:[1, 0, 0], range:[-120, 90], preference:0, tcp:useTCP});
      var cAxis = createAxis({coordinate:2, table:true, axis:[0, 0, 1], cyclic:true, range:getProperty("useTableDirectionCodes") ? [0, 359.9999] : undefined, preference:0, tcp:useTCP});
      machineConfiguration = new MachineConfiguration(aAxis, cAxis);
    } else if (masterAxis >= 0) {
      // Define Master (carrier) axis
      var rotaryVector = [0, 0, 0];
      rotaryVector[masterAxis] = rotary / Math.abs(rotary);
      useTCP = false; // Single rotary does not use TCP mode
      // CUSTOM: use masterAxis as the coordinate so a Y-rotary outputs B and a Z-rotary outputs C
      // (upstream hard-codes coordinate:0, which forces A regardless of rotaryTableAxis selection)
      var aAxis = createAxis({coordinate:masterAxis, table:true, axis:rotaryVector, cyclic:true, range:getProperty("useTableDirectionCodes") ? [0, 359.9999] : undefined, preference:0, tcp:useTCP});
      machineConfiguration = new MachineConfiguration(aAxis);
    }
    setMachineConfiguration(machineConfiguration);
    if (receivedMachineConfiguration) {
      warning(localize("The provided CAM machine configuration is overwritten by the postprocessor."));
      receivedMachineConfiguration = false; // CAM provided machine configuration is overwritten
    }
  }

  if (!receivedMachineConfiguration) {
    // multiaxis settings
    if (machineConfiguration.isHeadConfiguration()) {
      machineConfiguration.setVirtualTooltip(false); // translate the pivot point to the virtual tool tip for nonTCP rotary heads
    }

    // retract / reconfigure
    var performRewinds = false; // set to true to enable the retract/reconfigure logic
    if (performRewinds) {
      machineConfiguration.enableMachineRewinds(); // enables the retract/reconfigure logic
      safeRetractDistance = (unit == IN) ? 1 : 25; // additional distance to retract out of stock, can be overridden with a property
      safeRetractFeed = (unit == IN) ? 20 : 500; // retract feed rate
      safePlungeFeed = (unit == IN) ? 10 : 250; // plunge feed rate
      machineConfiguration.setSafeRetractDistance(safeRetractDistance);
      machineConfiguration.setSafeRetractFeedrate(safeRetractFeed);
      machineConfiguration.setSafePlungeFeedrate(safePlungeFeed);
      var stockExpansion = new Vector(toPreciseUnit(0.1, IN), toPreciseUnit(0.1, IN), toPreciseUnit(0.1, IN)); // expand stock XYZ values
      machineConfiguration.setRewindStockExpansion(stockExpansion);
    }

    // multi-axis feedrates
    if (machineConfiguration.isMultiAxisConfiguration()) {
      var useDPMFeeds = true;
      machineConfiguration.setMultiAxisFeedrate(
        useTCP ? FEED_FPM : useDPMFeeds ? FEED_DPM : FEED_INVERSE_TIME,
        useDPMFeeds ? 9999.99 : 99999.99, // maximum output value for inverse time feed rates
        useDPMFeeds ? DPM_COMBINATION : INVERSE_MINUTES, // INVERSE_MINUTES/INVERSE_SECONDS or DPM_COMBINATION/DPM_STANDARD
        0.5, // tolerance to determine when the DPM feed has changed
        (unit == MM) ? 1.0 : 0.1 // ratio of rotary accuracy to linear accuracy for DPM calculations
      );
      setMachineConfiguration(machineConfiguration);
    }
  }
  /* home positions */
  if (getProperty("safePositionMethod") == "G0") {
    // CNC would not fail but move to max position
    machineConfiguration.setHomePositionX(softLimitPositions.x);
    machineConfiguration.setHomePositionY(softLimitPositions.y);
    machineConfiguration.setRetractPlane(softLimitPositions.z);
  }
}
// End of machine configuration logic

// CUSTOM: tombstone rotary WCS offset state. Populated by initTombstoneRotaryWCS()
// in onOpen() once the machine configuration is known and all sections are visible.
var tombstoneRotaryCoord = -1; // 0=A, 1=B, 2=C; -1 means no offset applied
var tombstoneWCSRank = {};     // map: workOffset (numeric) -> 0-based rank
var tombstoneWCSCount = 0;

function initTombstoneRotaryWCS() {
  tombstoneRotaryCoord = -1;
  tombstoneWCSRank = {};
  tombstoneWCSCount = 0;
  if (!machineConfiguration.isMultiAxisConfiguration()) {
    return;
  }
  // Pick the cyclic table axis (the rotary tombstone axis). Prefer V (typically C)
  // on 5-axis configs since that is the rotary table; fall back to U for single-rotary.
  // Detected unconditionally (even when no tombstone offset properties are set) so
  // applyTombstoneRotaryOffset() can always normalize the rotary coord modulo 2*PI -
  // Fusion can otherwise produce two equivalent abc vectors that differ by 2*PI for
  // operationally-identical sections, which trips the `Vector.diff(...) > 1e-4`
  // workplane-change check in onSection and forces a spurious full retract.
  var candidates = [machineConfiguration.getAxisV(), machineConfiguration.getAxisU()];
  for (var i = 0; i < candidates.length; ++i) {
    var ax = candidates[i];
    if (ax && ax.isEnabled() && ax.isTable() && ax.isCyclic()) {
      tombstoneRotaryCoord = ax.getCoordinate();
      break;
    }
  }
  if (tombstoneRotaryCoord < 0) {
    return;
  }
  var spacing = getProperty("tombstoneRotarySpacing");
  if (!spacing || spacing <= 0) {
    return; // axis detected (for normalization), but no per-WCS rank offset to build
  }
  // Collect unique work offsets used in the program in ascending order (include
  // any zero/negative offset so the rank map covers every section's workOffset).
  var list = getUniqueWorkOffsets(true);
  for (var k = 0; k < list.length; ++k) {
    tombstoneWCSRank[list[k]] = k;
  }
  tombstoneWCSCount = list.length;
  if (tombstoneWCSCount > 1 && (tombstoneWCSCount - 1) * spacing >= 360) {
    error(subst(
      localize("Tombstone rotary WCS spacing of %1 deg with %2 work offsets wraps past 360 deg. Reduce the spacing or the number of work offsets so that (count - 1) * spacing < 360."),
      spacing, tombstoneWCSCount
    ));
  }
}

// CUSTOM: wrap an angle (radians) into [0, 2*PI). Shared by the tombstone rotary
// helpers below. applyTombstoneRotaryOffset keeps its own inline variant because
// of the (0, 2*PI] "marker" semantics documented there.
function wrap0to2Pi(rad) {
  var twoPi = Math.PI * 2;
  return ((rad % twoPi) + twoPi) % twoPi;
}

function applyTombstoneRotaryOffset(_section, abc) {
  if (tombstoneRotaryCoord < 0 || !_section) {
    return abc;
  }
  if (_section.isMultiAxis()) {
    return abc; // simultaneous multi-axis: abc is the initial tool axis, not a WCS index
  }
  var rank = tombstoneWCSRank[_section.workOffset];
  var spacing = getProperty("tombstoneRotarySpacing");
  var initial = getProperty("tombstoneRotaryInitial") || 0;
  var rankDeg = (rank != undefined && spacing > 0) ? rank * spacing : 0;
  var totalDeg = rankDeg + initial;
  var delta = toRad(totalDeg); // abc Vectors are in radians internally
  var v = [abc.x, abc.y, abc.z];
  var rotary = v[tombstoneRotaryCoord] + delta;
  // Always normalize the rotary coord modulo 2*PI. Fusion can produce two
  // equivalent abc representations for operationally-identical sections that
  // differ by 2*PI (e.g. one section's natural rotary = -PI/2, the next's =
  // 3*PI/2 - both physically B270). Without this normalization, the
  // `Vector.diff(defineWorkPlane(prev), defineWorkPlane(curr)).length > 1e-4`
  // check in onSection sees a 2*PI delta and flags a new work plane, forcing a
  // spurious full retract / OO88 rebuild even though the rotary doesn't move.
  //
  // The normalization range is conditional:
  //   - If a tombstone offset was applied (totalDeg != 0), wrap into (0, 2*PI]
  //     so a wrap-to-zero result (e.g. natural B-90 + initial 90) becomes 2*PI
  //     rather than 0. The 2*PI "marker" preserves abc.isNonZero() so downstream
  //     setWorkPlane / defineWorkPlane don't mistake the offset section for a
  //     true cancel-workplane case. The marker is collapsed back to 0 at the
  //     actual positionABC output site in setWorkPlane.
  //   - If no offset was applied (totalDeg == 0), wrap into [0, 2*PI) so a
  //     genuinely-zero section (natural rotary = 0) stays zero and correctly
  //     triggers the cancel-workplane path.
  var twoPi = Math.PI * 2;
  rotary = rotary % twoPi;
  if (rotary < 0) {
    rotary += twoPi;
  } else if (rotary == 0 && totalDeg != 0) {
    rotary = twoPi; // marker - see comment above
  }
  if (rotary == v[tombstoneRotaryCoord]) {
    return abc; // already normalized and no offset applied; avoid allocation
  }
  v[tombstoneRotaryCoord] = rotary;
  return new Vector(v[0], v[1], v[2]);
}

// CUSTOM: tombstone rotary WCS - returns the abc Vector to use for the program's
// opening positionABC() call (first section). Honors tombstoneRotaryInitial only;
// the per-WCS rank offset is applied later by applyTombstoneRotaryOffset() when
// the section's workplane is established.
function getTombstoneOpeningABC() {
  if (tombstoneRotaryCoord < 0) {
    return new Vector(0, 0, 0);
  }
  var initialDeg = getProperty("tombstoneRotaryInitial") || 0;
  if (!initialDeg) {
    return new Vector(0, 0, 0);
  }
  var v = [0, 0, 0];
  v[tombstoneRotaryCoord] = wrap0to2Pi(toRad(initialDeg));
  return new Vector(v[0], v[1], v[2]);
}

///////////////////////////////////////////////////////////////////////////////
// CUSTOM: Pallet changing (2-pallet APC) support.
//
// M60 swaps the two shuttle pallets. VPLTK is the common variable holding which
// pallet (1 or 2) is currently in the machine, so "load a specific pallet" is
// done by comparing VPLTK to the wanted pallet and issuing M60 only when it
// differs. Continuous mode duplicates the machining body once per pallet, with
// the second copy's part work offsets incremented by the unique-WCS count, and
// loops forever with a GOTO. See the "Pallet Changing (APC)" properties.
///////////////////////////////////////////////////////////////////////////////

// When true (Continuous capture phase), WCS numbers are emitted wrapped in
// PALLET_WCS_SENTINEL so the second pallet copy can increment them safely.
var palletCapturing = false;
var PALLET_WCS_SENTINEL = "\x01";

// Continuous-mode body accumulator. This kernel's output redirection is
// SINGLE-LEVEL (redirectToBuffer does not nest), and the subprogram machinery
// needs that one redirection for each subprogram body. So we cannot simply hold a
// body redirection open across the whole program. Instead we capture the main body
// into this string and "pause" it around every subprogram: palletBodyFlush() saves
// the buffered body and releases the redirection before a subprogram opens, and
// palletBodyResume() reopens an empty body buffer after the subprogram closes.
// null = not capturing (No-Pallets / Single modes are unaffected).
var palletBodyBuffer = null;

function palletBodyFlush() {
  // Only ever release the BODY redirection, never a subprogram's: redirectActive is
  // true exactly when a subprogram owns the (single) redirection, so we skip then.
  if (palletBodyBuffer !== null && !subprogramState.redirectActive && isRedirecting()) {
    palletBodyBuffer += getRedirectionBuffer();
    closeRedirection();
  }
}
function palletBodyResume() {
  if (palletBodyBuffer !== null) {
    redirectToBuffer();
  }
}

///////////////////////////////////////////////////////////////////////////////
// CUSTOM: "Output as subroutine" companion-file support.
//
// When the outputAsSubroutine property is on, Fusion's primary (.MIN) output is
// made into a tiny MAIN program (O<main> / CALL O<sub> / M2) and the entire
// toolpath subprogram (ending RTS) is captured here and written by the post to a
// companion "O<sub>.<ext>" file (default .SSB). This solves the fixed-extension
// limitation - the main is correctly .MIN and the subprogram is correctly .SSB,
// with no hand-renaming.
//
// The capture uses the same single-level-redirection dance as the pallet body
// buffer above: subBodyFlush() saves + releases the body redirection before a
// subprogram opens, subBodyResume() reopens it after. null = not capturing, so
// these are no-ops unless outputAsSubroutine is on. It is mutually exclusive with
// Continuous pallet mode (validated in onOpen), so the two buffers never coexist.
///////////////////////////////////////////////////////////////////////////////
var subBodyBuffer = null;

function subBodyFlush() {
  if (subBodyBuffer !== null && !subprogramState.redirectActive && isRedirecting()) {
    subBodyBuffer += getRedirectionBuffer();
    closeRedirection();
  }
}
function subBodyResume() {
  if (subBodyBuffer !== null) {
    redirectToBuffer();
  }
}

// The MAIN program's O-name (validated 1-4 alphanumeric, distinct from the
// toolpath program name which becomes the subprogram).
function getSubroutineMainName() {
  var name = String(getProperty("subroutineMainNumber")).toUpperCase();
  if (!/^[A-Z0-9]{1,4}$/.test(name)) {
    error(localize("Subroutine main program number must be 1-4 alphanumeric characters."));
  }
  if (name == String(getProgramName()).toUpperCase()) {
    error(localize("Subroutine main program number must differ from the toolpath program name."));
  }
  return name;
}

// Writes the small main program to the (primary) output: O<main>, a CALL of the
// toolpath subprogram, and M2. Called once from onOpen before body capture starts.
function writeSubroutineMainProgram() {
  writeln("O" + getSubroutineMainName());
  writeComment("MAIN PROGRAM - CALLS O" + getProgramName());
  writeBlock("CALL O" + getProgramName());
  writeBlock(mFormat.format(M.END));
  writeln("");
}

// Flushes the captured subprogram body to the companion O<sub>.<ext> file.
function writeSubroutineCompanionFile() {
  subBodyFlush(); // final flush of any buffered tail
  var body = subBodyBuffer;
  subBodyBuffer = null;
  var ext = String(getProperty("subroutineExtension")).replace(/^\./, "") || "SSB";
  var path = FileSystem.getCombinedPath(FileSystem.getFolderPath(getOutputPath()), getProgramName() + "." + ext);
  redirectToFile(path);
  write(body);
  closeRedirection();
}

// Returns the operand used in "IF [VPLTK EQ <expr>]": either a literal pallet
// number or a VC<index> common variable, per the 'palletStartSource' property.
function getStartPalletExpr() {
  if (getProperty("palletStartSource") == "variable") {
    return "VC" + getProperty("palletStartValue");
  }
  return String(getProperty("palletStartValue"));
}

// Sorted ascending list of the unique work offsets used across all sections.
// Independent of the tombstone spacing gate so it is always available. By default
// only positive offsets are returned; pass includeZero=true (tombstone rank map)
// to also include any zero/negative work offset.
function getUniqueWorkOffsets(includeZero) {
  var seen = {};
  var list = [];
  var n = getNumberOfSections();
  for (var s = 0; s < n; ++s) {
    var off = getSection(s).workOffset;
    if ((includeZero || off > 0) && !seen[off]) {
      seen[off] = true;
      list.push(off);
    }
  }
  list.sort(function (a, b) { return a - b; });
  return list;
}

// Per-pallet work-offset delta for Continuous mode = unique-WCS count.
function getPalletWcsIncrement() {
  return getUniqueWorkOffsets().length;
}

// Emits the start-of-program block that guarantees the wanted pallet is loaded:
// skip the M60 swap when VPLTK already equals the target, otherwise swap once
// (enough on a 2-pallet machine). Also plants the N<label> jump target used as
// the Continuous loop top.
function writeEnsureStartPallet(label) {
  var expr = getStartPalletExpr();
  writeComment("ENSURE PALLET " + expr + " IS LOADED");
  writeBlock("IF [VPLTK EQ " + expr + "] N" + label);
  writeBlock(mFormat.format(M.PALLET_CHANGE), "(PALLET CHANGE)");
  writeLabelBlock(label);
}

// CUSTOM: writes a named-sequence label block (e.g. NSTART) WITHOUT a leading
// sequence number. Okuma rejects two N-words in one block, so writeBlock's
// automatic "N5" prefix would produce an illegal "N5 NSTART" line. The label
// itself (N + up to 5 alphanumerics) is the block's only N-word.
function writeLabelBlock(label) {
  writeWords("N" + label + getSetting("writeBlockSuffix", ""));
}

// WCS-number formatters. During Continuous capture they wrap the number in the
// sentinel so the per-pallet replay can increment it; otherwise they behave
// exactly like the original output (hFormat / xyzFormat).
function wcsH(n) {
  if (palletCapturing) {
    return "H" + PALLET_WCS_SENTINEL + n + PALLET_WCS_SENTINEL;
  }
  return hFormat.format(n);
}
function wcsPH(n) {
  if (palletCapturing) {
    return "HH=" + PALLET_WCS_SENTINEL + n + PALLET_WCS_SENTINEL;
  }
  return "HH=" + xyzFormat.format(n);
}

// Replaces every sentinel-wrapped WCS number in a captured body with the number
// plus 'delta' (delta 0 reproduces the originals). The H/PH= prefix is already
// literal text in the buffer, so only the bare number is substituted.
function substitutePalletWcs(body, delta) {
  if (!delta) {
    return body.replace(new RegExp(PALLET_WCS_SENTINEL, "g"), "");
  }
  var re = new RegExp(PALLET_WCS_SENTINEL + "(\\d+)" + PALLET_WCS_SENTINEL, "g");
  return body.replace(re, function (_, num) {
    return String(parseInt(num, 10) + delta);
  });
}

// Validates the pallet properties and (for Continuous) that the incremented
// second-pallet offsets stay within the WCS range and clear of the reserved
// fixtureOffsetWCS. Called from onOpen once all sections are visible.
function validatePalletConfiguration() {
  var mode = getProperty("palletMode");
  if (mode == "none") {
    return;
  }
  var label = String(getProperty("palletLoopLabel"));
  if (!/^[A-Za-z0-9]{1,5}$/.test(label)) {
    error(localize("Continuous loop label must be alphanumeric and 1-5 characters."));
    return;
  }
  if (getProperty("palletStartSource") == "pallet") {
    var p = getProperty("palletStartValue");
    if (p != 1 && p != 2) {
      error(localize("Starting pallet value must be 1 or 2 when the source is 'Pallet number'."));
      return;
    }
  }
  if (mode != "continuous") {
    return;
  }
  if (typeof isInspectionOperation == "function") {
    for (var i = 0; i < getNumberOfSections(); ++i) {
      if (isInspectionOperation(getSection(i))) {
        error(localize("Continuous pallet mode is incompatible with inspection operations (both rely on GOTO and sequence numbers)."));
        return;
      }
    }
  }
  if (getProperty("useLiveConnection")) {
    error(localize("Continuous pallet mode is incompatible with the live connection (both rely on GOTO and sequence numbers)."));
    return;
  }
  var offsets = getUniqueWorkOffsets();
  if (offsets.length == 0) {
    error(localize("Continuous pallet mode requires at least one work offset."));
    return;
  }
  var increment = offsets.length;
  for (var k = 0; k < offsets.length; ++k) {
    var shifted = offsets[k] + increment;
    if (shifted > 200) {
      error(subst(localize("Continuous pallet mode would shift work offset %1 to %2, exceeding the maximum (200). Renumber the work offsets lower."), offsets[k], shifted));
      return;
    }
    if (shifted == fixtureOffsetWCS) {
      error(subst(localize("Continuous pallet mode would shift work offset %1 onto the reserved fixture offset (%2). Renumber the work offsets to avoid it."), offsets[k], fixtureOffsetWCS));
      return;
    }
  }
  // Warn (non-fatal) when the offsets are not a contiguous block, because the
  // increment-by-count scheme then risks pallet-2 offsets colliding with pallet-1.
  var contiguous = true;
  for (var j = 1; j < offsets.length; ++j) {
    if (offsets[j] != offsets[j - 1] + 1) {
      contiguous = false;
      break;
    }
  }
  if (!contiguous) {
    warning(localize("Continuous pallet mode: work offsets are not contiguous; the incremented pallet-2 offsets may overlap pallet-1. Use a contiguous block (e.g. H1-H4) to be safe."));
  }
}

// CUSTOM: pattern instance index map — built in onOpen, consumed in onSection.
// Maps String(patternId) -> [sectionId, ...] in section order.
var wcsPatternIndex;

// CUSTOM: index all patterned sections (multi-WCS and other patterns) so
// writeSectionHeader can append [instance/total] to the operation comment.
function buildPatternIndex() {
  wcsPatternIndex = {};
  var n = getNumberOfSections();
  for (var i = 0; i < n; ++i) {
    var section = getSection(i);
    var patternId = section.getPatternId();
    if (patternId !== 0) {
      var key = String(patternId);
      if (!wcsPatternIndex[key]) { wcsPatternIndex[key] = []; }
      wcsPatternIndex[key].push(section.getId());
    }
  }
}

function onOpen() {
  // circularOutputAccuracy = xyzFormat.getNumberOfDecimals();
  buildPatternIndex();
  // define and enable machine configuration
  receivedMachineConfiguration = machineConfiguration.isReceived();
  if (typeof defineMachine == "function") {
    defineMachine(); // hardcoded machine configuration
  }
  activateMachine(); // enable the machine optimizations and settings

  // CUSTOM: flood-includes-mist -- patch the coolants table so any flood-based mode
  // also fires M125 (mist) when the property is on. Done here once, before any coolant
  // codes fly. COOLANT_FLOOD_MIST is left alone (mist is always explicit there).
  if (getProperty("floodIncludesMist")) {
    var coolants = settings.coolant.coolants;
    for (var i = 0; i < coolants.length; ++i) {
      if (coolants[i].id === COOLANT_FLOOD) {
        coolants[i].on = [M.COOLANT_FLOOD, M.COOLANT_MIST];                          // M8 + M125
      } else if (coolants[i].id === COOLANT_FLOOD_THROUGH_TOOL) {
        coolants[i].on = [M.COOLANT_FLOOD, M.COOLANT_THROUGH, M.COOLANT_MIST];       // M8 + M51 + M125
      }
    }
  }

  // CUSTOM: build the tombstone rotary WCS rank map (after the machine is known).
  initTombstoneRotaryWCS();

  if (!getProperty("useClampCodes")) {
    fourthAxisClamp.disable();
    fifthAxisClamp.disable();
    sixthAxisClamp.disable();
  }
  casModal.format(M.CAS_ON); // CAS enabled by default

  settings.workPlaneMethod.useTiltedWorkplane = getProperty("tiltedWorkPlaneMethod", "none") != "none";
  settings.retract.homeXY.onIndexing = getProperty("forceHomeOnIndexing") ? {axes:[X, Y]} : false;
  fixtureOffsetWCS = getProperty("fixtureOffsetWCS", fixtureOffsetWCS);
  rotaryOffsetWCS = getProperty("rotaryOffsetWCS", rotaryOffsetWCS);

  saveShowSequenceNumbers = getProperty("showSequenceNumbers");
  loadMonitorVal = getProperty("loadMonitorVal");

  gRotationModal.format(getProperty("tiltedWorkPlaneMethod") == "G605" ? 604 : 10);

  if (!getProperty("separateWordsWithSpace")) {
    setWordSeparator("");
  }

  // CUSTOM: "Output as subroutine" - write the small MAIN program to Fusion's
  // primary (.MIN) output, then begin capturing the whole toolpath subprogram into
  // subBodyBuffer; onClose flushes it to the O<sub>.<ext> companion file. Everything
  // emitted from the O<program> header onward thus lands in the subprogram file.
  if (getProperty("outputAsSubroutine")) {
    if (getProperty("palletMode") == "continuous") {
      error(localize("Output as subroutine is incompatible with Continuous pallet mode (both capture the whole program body)."));
    }
    writeSubroutineMainProgram();
    sequenceNumber = undefined; // restart block numbering for the subprogram file
    subBodyBuffer = "";
    redirectToBuffer();
  }

  writeln("O" + getProgramName());
  writeShopJoke();        // CUSTOM: shop joke -- random ribbing in the header (pool refreshed by tools/refresh-jokes.ps1)
  writeAxisZeroLocations(); // CUSTOM: optional X/Y/Z zero labels directly below the joke
  writeComment(programComment);
  writeProgramHeader();
  warnMisalignedTaps(); // CUSTOM: warn on taps whose size/pitch combo isn't in the tap table
  writeToolCheckStart();

  if (typeof inspectionWriteVariables == "function") {
    inspectionWriteVariables();
  }

  // absolute coordinates and feed per min
  writeBlock(gFormat.format(G.COMP_CANCEL), gCycleModal.format(G.CYCLE_CANCEL), gAbsIncModal.format(G.ABSOLUTE), gFeedModeModal.format(G.FEED_PER_MIN), gPlaneModal.format(G.PLANE_XY));
  // writeBlock("VINCH=" + (unit == MM ? 2 : 3));
  writeBlock(gUnitModal.format(unit == MM ? G.UNIT_MM : G.UNIT_INCH));

  // enable tool life monitoring
  writeBlock(getProperty("toolLifeMonitor") ? "TLFON" : "");
  validateCommonParameters();

  // CUSTOM: pallet changing (APC). All header/init output above is emitted once
  // per program and is NOT part of the machining body. For Single/Continuous we
  // now guarantee the correct pallet is loaded; for Continuous we then begin
  // capturing the machining body so onClose can replay it once per pallet with
  // incremented work offsets.
  validatePalletConfiguration();
  var palletMode = getProperty("palletMode");
  if (palletMode != "none") {
    writeln("");
    writeEnsureStartPallet(getProperty("palletLoopLabel"));
  }
  if (palletMode == "continuous") {
    palletCapturing = true;
    palletBodyBuffer = ""; // begin accumulating the machining body (see palletBodyFlush/Resume)
    redirectToBuffer();
  }
}

function setSmoothing(mode) {
  smoothingSettings = settings.smoothing;
  if (mode == smoothing.isActive && (!mode || !smoothing.isDifferent) && !smoothing.force) {
    return; // return if smoothing is already active or is not different
  }
  if (validateLengthCompensation && smoothingSettings.cancelCompensation) {
    validate(!state.lengthCompensationActive, "Length compensation is active while trying to update smoothing.");
  }

  if (mode) { // enable smoothing
    var tolerance = Math.min(smoothing.tolerance * 4, toUnit(0.05, MM));
    var smoothingCodes = !getProperty("useSmoothingNURBS") ? "E" + xyzFormat.format(tolerance) :
      formatWords("E" + xyzFormat.format(tolerance),
        "D" + xyzFormat.format(smoothing.tolerance),
        "I2",
        "L" + xyzFormat.format(toPreciseUnit(19, MM)),
        "R" + xyzFormat.format(toPreciseUnit(0.002, MM)));
    writeBlock(gFormat.format(G.SMOOTHING_ON),
      "F" + feedFormat.format(currentSection.getMaximumFeedrate()),
      "J" + xyzFormat.format(smoothing.level),
      smoothingCodes
    );
  } else { // disable smoothing
    writeBlock(gFormat.format(G.SMOOTHING_OFF));
  }
  smoothing.isActive = mode;
  smoothing.force = false;
  smoothing.isDifferent = false;
}

// CUSTOM: write the per-section header - a blank separator line, the operation
// comment (with a [n/total] suffix for patterned / multi-WCS instances), and, on
// a tool change, the tool description and the formatted tool comment.
function writeSectionHeader(insertToolCall) {
  writeln("");
  var opComment = getParameter("operation-comment", "");
  var patternId = currentSection.getPatternId();
  if (patternId !== 0) {
    var group = wcsPatternIndex[String(patternId)];
    if (group && group.length > 1) {
      opComment += " [" + (group.indexOf(currentSection.getId()) + 1) + "/" + group.length + "]";
    }
  }
  writeComment(opComment);
  if (insertToolCall && currentSection.getTool()) {
    var descParts = [];
    if (tool.description) { descParts.push(tool.description); }
    if (tool.vendor)      { descParts.push(tool.vendor); }
    if (tool.productId)   { descParts.push(tool.productId); }
    if (descParts.length > 0) { writeComment(descParts.join(" - ")); }
    writeComment(getToolComment(tool));
  }
}

function onSection() {
  var forceSectionRestart = optionalSection && !currentSection.isOptional();
  optionalSection = currentSection.isOptional();
  var insertToolCall = isToolChangeNeeded("number") || forceSectionRestart;
  var newWorkOffset = isNewWorkOffset() || forceSectionRestart;
  var newWorkPlane = isNewWorkPlane() || forceSectionRestart || (typeof defineWorkPlane == "function" &&
    Vector.diff(defineWorkPlane(getPreviousSection(), false), defineWorkPlane(currentSection, false)).length > 1e-4);
  initializeSmoothing(); // initialize smoothing mode

  // CUSTOM: clearance-height WCS changes. Fusion ends each section at its
  // programmed clearance height. For a pure same-tool WCS change, leave tool
  // length compensation active and let writeInitialPositioning raise farther to
  // the next section's initial clearance (when needed) before its XY move. Every
  // other retract reason keeps the stock full-retract path below.
  var clearanceHeightWCSChange = getProperty("useClearanceHeightBetweenWCS") &&
    !isFirstSection() && newWorkOffset && !insertToolCall && !newWorkPlane &&
    !smoothing.cancel && !state.tcpIsActive && !tcp.isSupportedByOperation &&
    !getPreviousSection().isMultiAxis() && !currentSection.isMultiAxis();

  if (insertToolCall || (newWorkOffset && !clearanceHeightWCSChange) || newWorkPlane || smoothing.cancel || state.tcpIsActive || currentSection.isMultiAxis()) {
    var purgeThroughSpindleAir = false;
    if (insertToolCall && !isFirstSection()) {
      purgeThroughSpindleAir = coolantOffWithThroughSpindlePurge(); // turn off coolant (+ start through-spindle air purge) before retract during tool change
      onCommand(COMMAND_STOP_SPINDLE); // stop spindle before retract during tool change
    }
    if (!isFirstSection() && (insertToolCall || newWorkPlane)) {
      cancelWorkPlane();
    }
    writeRetract(Z); // retract
    if (purgeThroughSpindleAir) {
      stopThroughSpindleAirPurge(); // stop through-spindle air now that the tool is clear of the part
    }
    if (insertToolCall && !isFirstSection()) {
      writeBreakControl(getPreviousSection().getTool()); // break-check the finishing tool before its tool change
    }
    disableLengthCompensation();
    setCAS(true);
    if (isFirstSection()) {
      cancelWorkPlane(machineConfiguration.isMultiAxisConfiguration() && settings.workPlaneMethod.useTiltedWorkplane);
      if (machineConfiguration.isMultiAxisConfiguration()) {
        // CUSTOM: tombstone rotary WCS - open the program at the configured
        // initial rotary offset instead of B0, so a program running on a
        // station that is not at the rotary home position lines up correctly.
        positionABC(getTombstoneOpeningABC());
      }
      forceABC();
    } else {
      if (insertToolCall || smoothing.cancel) {
        setSmoothing(false);
      }
    }
  }

  // CUSTOM: flush every buffered Manual NC as its own labeled block (blank line +
  // (operation-comment) header + expanded content), after the previous section's
  // wrap-up and before this section's own header. Same shape a real toolpath
  // section uses, so Manual NC operations look visually identical in the output.
  executeManualNC();

  writeSectionHeader(insertToolCall);

  if (getProperty("showNotes") && hasParameter("notes")) {
    writeSectionNotes();
  }

  // tool change
  writeToolCall(tool, insertToolCall);
  startSpindle(tool, insertToolCall);

  // enable simplified spindle load monitoring
  setSpindleLoadMonitor(true, insertToolCall);

  // write parametric feedrate table
  if (typeof initializeParametricFeeds == "function") {
    initializeParametricFeeds(insertToolCall);
  }
  // Output modal commands here
  sectionFeedMode = FEED_PER_MINUTE; // CUSTOM: feed per rev - reset to default; onFeedMode() will switch to G95 if Fusion sends per-rev feeds for this section
  writeBlock(gPlaneModal.format(G.PLANE_XY), gAbsIncModal.format(G.ABSOLUTE), gFeedModeModal.format(G.FEED_PER_MIN));

  // wcs
  if (insertToolCall) { // force work offset when changing tool
    currentWorkOffset = undefined;
  }
  writeWCS(currentSection, true);

  if (settings.workPlaneMethod.useTiltedWorkplane && currentWorkOffset == fixtureOffsetWCS) {
    error(subst(localize("Work offset %1 is reserved for the fixture offset macro, please specify a different work offset."), fixtureOffsetWCS));
  }
  if (settings.workPlaneMethod.useTiltedWorkplane && currentWorkOffset == rotaryOffsetWCS) {
    error(subst(localize("Work offset %1 is reserved for the rotary offset macro, please specify a different work offset."), rotaryOffsetWCS));
  }

  forceAny();
  var abc = defineWorkPlane(currentSection, !machineConfiguration.isHeadConfiguration());

  setProbeAngle(); // output probe angle rotations if required

  setCoolant(tool.coolant);

  if (getProperty("useChipConveyor") && isFirstSection()) {
    writeBlock(mFormat.format(M.CHIP_CONVEYOR_ON));
  }
  if (tcp.isSupportedByOperation) {
    setCAS(false);
  }

  var initialPosition = getFramePosition(currentSection.getInitialPosition());
  var isRequired = insertToolCall || state.retractedZ || !state.lengthCompensationActive || (!isFirstSection() && getPreviousSection().isMultiAxis());
  writeInitialPositioning(initialPosition, isRequired);

  // enable Tool Posture Offset Control
  if (getProperty("useTPOC") && tcp.isSupportedByOperation) {
    writeBlock(
      gFormat.format(G.TPOC_ON),
      conditional(machineConfiguration.isMachineCoordinate(0), "A" + abcFormat.format(toRad(0.2))),
      conditional(machineConfiguration.isMachineCoordinate(1), "B" + abcFormat.format(toRad(0.2))),
      conditional(machineConfiguration.isMachineCoordinate(2), "C" + abcFormat.format(toRad(0.2))),
      "P" + abcFormat.format(toRad(0.2)),
      "R" + abcFormat.format(toRad(0.2))
    );
  }

  setSmoothing(smoothing.isAllowed);

  if (isProbeOperation()) {
    validate(probeVariables.probeAngleMethod != "G68", "You cannot probe while G11 Rotation is in effect.");
    // CUSTOM: Renishaw O9901 macros handle their own probe spin-on; skip O9832.
    if (!getProperty("useRenishawProbing")) {
      writeBlock(settings.probing.macroCall + 9832); // spin the probe on
    }
    inspectionCreateResultsFileHeader();
    feedOutput.reset();
  }
  if (typeof inspectionProcessSectionStart == "function") {
    inspectionProcessSectionStart();
  }

  // CUSTOM: M300 cycle-time reduction. The spindle was started with M300 above, so the
  // positioning rapids ran without waiting for it to reach speed. Re-issue the bare M3/M4
  // now - after all positioning, immediately before the cut/subprogram call - to wait for
  // the spindle answer signal before cutting begins. See COMMAND_START_SPINDLE.
  if (spindleConfirmPending) {
    writeBlock(mFormat.format(tool.clockwise ? M.SPINDLE_CW : M.SPINDLE_CCW));
    spindleConfirmPending = false;
  }

  if (subprogramsAreSupported()) {
    subprogramDefine(initialPosition, abc); // define subprogram
  }
}

function toTitleCase(str) {
  var words = str.split(" ");
  for (var i = 0; i < words.length; i++) {
    if (words[i].length > 0) {
      words[i] = words[i].charAt(0).toUpperCase() + words[i].slice(1);
    }
  }
  return words.join(" ");
}

// Returns the friendly name from a diameter-keyed table (drills, end mills).
// Strips a trailing " in" from names so fractional names read cleanly.
function getFriendlySize(table, targetDecimal) {
  if (!table || table.length === 0) return null;
  var key = (unit == MM) ? "mm" : "inch";
  var tolerance = Math.max(targetDecimal * 0.005, (unit == MM) ? 0.005 : 0.0002);
  var best = null;
  var bestDiff = tolerance;
  for (var i = 0; i < table.length; i++) {
    var diff = Math.abs(targetDecimal - table[i][key]);
    if (diff < bestDiff) {
      bestDiff = diff;
      best = table[i];
    }
  }
  return best ? best.name.replace(/ in$/, "") : null;
}

// Returns the friendly name from a tap table, matching on both diameter and pitch.
function getFriendlyTapSize(table, targetDiameter, targetPitch) {
  if (!table || table.length === 0) return null;
  var diamKey = (unit == MM) ? "mm" : "inch";
  var diamTolerance = Math.max(targetDiameter * 0.005, (unit == MM) ? 0.005 : 0.0002);
  for (var i = 0; i < table.length; i++) {
    if (Math.abs(targetDiameter - table[i][diamKey]) > diamTolerance) continue;
    // In inch mode compare pitch to 1/tpi; in mm mode compare pitch directly.
    var entryPitch = (unit == MM) ? table[i].pitch : (1.0 / table[i].tpi);
    var pitchTolerance = Math.max(entryPitch * 0.01, (unit == MM) ? 0.002 : 0.00005);
    if (Math.abs(targetPitch - entryPitch) <= pitchTolerance) {
      return table[i].name;
    }
  }
  return null;
}

// CUSTOM: tap tool-table alignment check. A mis-programmed tap (a thread pitch / TPI
// that doesn't belong to its diameter) won't resolve to a friendly name, so the size
// confirmation silently disappears from the header comment. This returns a descriptive
// warning string for such a tap, or null when its diameter/pitch combo is in the table.
function getTapMismatchWarning(tool) {
  var table = sizeTables.tap;
  if (!table || table.length === 0) return null;
  var targetDiameter = tool.diameter;
  var targetPitch = tool.getThreadPitch();
  if (targetPitch <= 0) return null; // no usable pitch to validate against

  // If it already resolves to a friendly name, the size/pitch combo is valid.
  if (getFriendlyTapSize(table, targetDiameter, targetPitch)) return null;

  var diamKey = (unit == MM) ? "mm" : "inch";
  var diamTolerance = Math.max(targetDiameter * 0.005, (unit == MM) ? 0.005 : 0.0002);

  // Collect the standard pitches the tap table offers at this diameter (if any).
  var expected = [];
  for (var i = 0; i < table.length; i++) {
    if (Math.abs(targetDiameter - table[i][diamKey]) > diamTolerance) continue;
    expected.push((unit == MM)
      ? ("P" + table[i].pitch + " (" + table[i].name + ")")
      : (table[i].tpi + " TPI (" + table[i].name + ")"));
  }

  var tStr = "T" + toolFormat.format(tool.number);
  var diaStr = formatSizeDecimal(targetDiameter);
  var pitchStr = (unit == MM)
    ? ("P" + (Math.round(targetPitch * 1000) / 1000))
    : (Math.round(1.0 / targetPitch) + " TPI");

  if (expected.length > 0) {
    return subst(localize("Tap %1 (dia %2): programmed pitch %3 does not match the tap table for this diameter. Expected %4. Verify the tool definition."),
      tStr, diaStr, pitchStr, expected.join(", "));
  }
  return subst(localize("Tap %1 (dia %2, pitch %3) does not match any entry in the tap table. Verify the tool definition."),
    tStr, diaStr, pitchStr);
}

// CUSTOM: scan every tap used in the program once (from onOpen) and warn on any whose
// diameter/pitch combo is absent from the tap table.
function warnMisalignedTaps() {
  var tools = getToolTable();
  for (var i = 0; i < tools.getNumberOfTools(); ++i) {
    var tool = tools.getTool(i);
    if (tool.type != TOOL_TAP_RIGHT_HAND && tool.type != TOOL_TAP_LEFT_HAND) continue;
    var msg = getTapMismatchWarning(tool);
    if (msg) {
      warning(msg);
    }
  }
}

// Formats a size value with xyzFormat but guarantees at least one decimal place.
// Handles three cases from FORMAT_REAL: "2" (no dot), "2." (trailing dot), "2.5" (ok).
function formatSizeDecimal(val) {
  var s = xyzFormat.format(val);
  if (s.indexOf(".") === -1) { return s + ".0"; }
  if (s.charAt(s.length - 1) === ".") { return s + "0"; }
  return s;
}

// Pads string s with trailing spaces to at least width n.
function padRight(s, n) {
  while (s.length < n) { s += " "; }
  return s;
}

// CUSTOM: tool-type predicates shared by getToolComponents. Each underlying list
// was previously spelled out twice; the two flute/DOC milling lists differ only by
// TOOL_MILLING_THREAD and the two drill lists only by TOOL_COUNTER_SINK, so the
// shared core lives here and the differing member is added explicitly at each site.
function isDrillFamily(t) {
  return t == TOOL_DRILL || t == TOOL_DRILL_CENTER || t == TOOL_DRILL_SPOT ||
         t == TOOL_BORING_BAR || t == TOOL_COUNTER_BORE || t == TOOL_REAMER;
}
function isMillingFluteType(t) {
  return t == TOOL_MILLING_END_FLAT   || t == TOOL_MILLING_END_BALL  ||
         t == TOOL_MILLING_END_BULLNOSE || t == TOOL_MILLING_FACE    ||
         t == TOOL_MILLING_SLOT        || t == TOOL_MILLING_RADIUS   ||
         t == TOOL_MILLING_CHAMFER     || t == TOOL_MILLING_DOVETAIL ||
         t == TOOL_MILLING_TAPERED     || t == TOOL_MILLING_LOLLIPOP ||
         t == TOOL_MILLING_FORM;
}

// Returns a structured object with all displayable tool attributes split into fields.
// Used by both getToolComment (flowing per-section comment) and the aligned header tool list.
function getToolComponents(tool) {
  var t = tool.type;

  // Friendly size name lookup
  var friendly = null;
  if (isDrillFamily(t)) {
    friendly = getFriendlySize(sizeTables.drill, tool.diameter);
  } else if (t == TOOL_TAP_RIGHT_HAND || t == TOOL_TAP_LEFT_HAND) {
    friendly = getFriendlyTapSize(sizeTables.tap, tool.diameter, tool.getThreadPitch());
  } else {
    friendly = getFriendlySize(sizeTables.endmill, tool.diameter);
  }

  var decimal = formatSizeDecimal(tool.diameter);

  // Display type name — abbreviate tap handedness for brevity; rename Form Mill
  var typeName;
  if (t == TOOL_TAP_RIGHT_HAND) {
    typeName = "Tap RH";
  } else if (t == TOOL_TAP_LEFT_HAND) {
    typeName = "Tap LH";
  } else if (t == TOOL_MILLING_FORM) {
    typeName = "Specialty Mill";
  } else {
    typeName = toTitleCase(getToolTypeName(t));
  }

  // Extras — ordered attribute tokens (angle, CR, flute count, pitch, flute length)
  var extras = [];

  var showAngle = (t == TOOL_DRILL        || t == TOOL_DRILL_CENTER    || t == TOOL_DRILL_SPOT ||
                   t == TOOL_COUNTER_SINK || t == TOOL_MILLING_CHAMFER ||
                   t == TOOL_MILLING_TAPERED || t == TOOL_MILLING_DOVETAIL);
  if (tool.taperAngle > 0 && tool.taperAngle < Math.PI && showAngle) {
    extras.push(taperFormat.format(tool.taperAngle) + "deg");
  }

  if (t == TOOL_MILLING_FACE && tool.taperAngle > 0 && tool.taperAngle < Math.PI / 2) {
    extras.push("LA=" + taperFormat.format(Math.PI / 2 - tool.taperAngle) + "deg");
  }

  if (tool.cornerRadius && t != TOOL_MILLING_END_BALL && t != TOOL_MILLING_LOLLIPOP) {
    extras.push("CR=" + formatSizeDecimal(tool.cornerRadius));
  }

  if (isMillingFluteType(t)) {
    if (tool.numberOfFlutes > 0) { extras.push(tool.numberOfFlutes + "FL"); }
  }

  if (t == TOOL_MILLING_THREAD && tool.getThreadPitch() > 0) {
    if (unit == MM) {
      extras.push("P" + formatSizeDecimal(tool.getThreadPitch()));
    } else {
      extras.push(Math.round(1.0 / tool.getThreadPitch()) + " TPI");
    }
  }

  if (tool.fluteLength > 0) {
    if (isMillingFluteType(t) || t == TOOL_MILLING_THREAD) {
      extras.push("DOC=" + formatSizeDecimal(tool.fluteLength));
    } else if (isDrillFamily(t) || t == TOOL_COUNTER_SINK) {
      extras.push("FL=" + formatSizeDecimal(tool.fluteLength));
    }
  }

  return {
    tStr    : "T" + toolFormat.format(tool.number),
    friendly: friendly,
    decimal : decimal,
    typeName: typeName,
    extras  : extras
  };
}

// Returns a flowing single-line tool comment for use in per-section headers.
// Format: <size> [<dec>] <Type> <angle> <CR> <nFL> <DOC/FL> - T<n>
function getToolComment(tool) {
  var c = getToolComponents(tool);
  var sizeStr = c.friendly ? (c.friendly + " [" + c.decimal + "]") : ("[" + c.decimal + "]");
  var parts = sizeStr + " " + c.typeName;
  if (c.extras.length > 0) { parts += " " + c.extras.join(" "); }
  return parts + " - " + c.tStr;
}

var sizeTables = {
  "drill": [
    { "name": "#107"      , "inch": 0.0019, "mm": 0.0483 },
    { "name": "0.05 mm"   , "inch": 0.002 , "mm": 0.05 },
    { "name": "#106"      , "inch": 0.0023, "mm": 0.0584 },
    { "name": "#105"      , "inch": 0.0027, "mm": 0.0686 },
    { "name": "#104"      , "inch": 0.0031, "mm": 0.0787 },
    { "name": "#103"      , "inch": 0.0035, "mm": 0.0889 },
    { "name": "#102"      , "inch": 0.0039, "mm": 0.0991 },
    { "name": "0.1 mm"    , "inch": 0.0039, "mm": 0.0991 },
    { "name": "#101"      , "inch": 0.0043, "mm": 0.1092 },
    { "name": "#100"      , "inch": 0.0047, "mm": 0.1194 },
    { "name": "#99"       , "inch": 0.0051, "mm": 0.1295 },
    { "name": "#98"       , "inch": 0.0055, "mm": 0.1397 },
    { "name": "#97"       , "inch": 0.0059, "mm": 0.1499 },
    { "name": "#96"       , "inch": 0.0063, "mm": 0.16 },
    { "name": "#95"       , "inch": 0.0067, "mm": 0.1702 },
    { "name": "#94"       , "inch": 0.0071, "mm": 0.1803 },
    { "name": "#93"       , "inch": 0.0075, "mm": 0.1905 },
    { "name": "0.2 mm"    , "inch": 0.0079, "mm": 0.2 },
    { "name": "#92"       , "inch": 0.0079, "mm": 0.2007 },
    { "name": "#91"       , "inch": 0.0083, "mm": 0.2108 },
    { "name": "#90"       , "inch": 0.0087, "mm": 0.221 },
    { "name": "#89"       , "inch": 0.0091, "mm": 0.2311 },
    { "name": "#88"       , "inch": 0.0095, "mm": 0.2413 },
    { "name": "#87"       , "inch": 0.01  , "mm": 0.254 },
    { "name": "#86"       , "inch": 0.0105, "mm": 0.2667 },
    { "name": "#85"       , "inch": 0.011 , "mm": 0.2794 },
    { "name": "#84"       , "inch": 0.0115, "mm": 0.2921 },
    { "name": "0.3 mm"    , "inch": 0.0118, "mm": 0.3 },
    { "name": "#83"       , "inch": 0.012 , "mm": 0.3048 },
    { "name": "#82"       , "inch": 0.0125, "mm": 0.3175 },
    { "name": "#81"       , "inch": 0.013 , "mm": 0.3302 },
    { "name": "#80"       , "inch": 0.0135, "mm": 0.3429 },
    { "name": "#79"       , "inch": 0.0145, "mm": 0.368 },
    { "name": "1/64 in"   , "inch": 0.0156, "mm": 0.3969 },
    { "name": "0.4 mm"    , "inch": 0.0158, "mm": 0.4 },
    { "name": "#78"       , "inch": 0.016 , "mm": 0.4064 },
    { "name": "#77"       , "inch": 0.018 , "mm": 0.4572 },
    { "name": "0.5 mm"    , "inch": 0.0197, "mm": 0.5 },
    { "name": "#76"       , "inch": 0.02  , "mm": 0.508 },
    { "name": "#75"       , "inch": 0.021 , "mm": 0.5334 },
    { "name": "#74"       , "inch": 0.0225, "mm": 0.5715 },
    { "name": "0.6 mm"    , "inch": 0.0236, "mm": 0.6 },
    { "name": "#73"       , "inch": 0.024 , "mm": 0.6096 },
    { "name": "#72"       , "inch": 0.025 , "mm": 0.635 },
    { "name": "#71"       , "inch": 0.026 , "mm": 0.6604 },
    { "name": "0.7 mm"    , "inch": 0.0276, "mm": 0.7 },
    { "name": "#70"       , "inch": 0.028 , "mm": 0.7112 },
    { "name": "#69"       , "inch": 0.0292, "mm": 0.7417 },
    { "name": "#68"       , "inch": 0.031 , "mm": 0.7874 },
    { "name": "1/32 in"   , "inch": 0.0313, "mm": 0.7938 },
    { "name": "0.8mm"     , "inch": 0.0315, "mm": 0.8 },
    { "name": "#67"       , "inch": 0.032 , "mm": 0.8128 },
    { "name": "#66"       , "inch": 0.033 , "mm": 0.8382 },
    { "name": "#65"       , "inch": 0.035 , "mm": 0.889 },
    { "name": "0.9 mm"    , "inch": 0.0354, "mm": 0.9 },
    { "name": "#64"       , "inch": 0.036 , "mm": 0.9144 },
    { "name": "#63"       , "inch": 0.037 , "mm": 0.9398 },
    { "name": "#62"       , "inch": 0.038 , "mm": 0.9652 },
    { "name": "#61"       , "inch": 0.039 , "mm": 0.9906 },
    { "name": "1 mm"      , "inch": 0.0394, "mm": 1 },
    { "name": "#60"       , "inch": 0.04  , "mm": 1.016 },
    { "name": "#59"       , "inch": 0.041 , "mm": 1.0414 },
    { "name": "#58"       , "inch": 0.042 , "mm": 1.0668 },
    { "name": "#57"       , "inch": 0.043 , "mm": 1.0922 },
    { "name": "1.1 mm"    , "inch": 0.0433, "mm": 1.1 },
    { "name": "#56"       , "inch": 0.0465, "mm": 1.1811 },
    { "name": "3/64 in"   , "inch": 0.0469, "mm": 1.1906 },
    { "name": "1.2 mm"    , "inch": 0.0472, "mm": 1.2 },
    { "name": "1.3 mm"    , "inch": 0.0512, "mm": 1.3 },
    { "name": "#55"       , "inch": 0.052 , "mm": 1.3208 },
    { "name": "#54"       , "inch": 0.055 , "mm": 1.397 },
    { "name": "1.4 mm"    , "inch": 0.0551, "mm": 1.4 },
    { "name": "1.5 mm"    , "inch": 0.0591, "mm": 1.5 },
    { "name": "#53"       , "inch": 0.0595, "mm": 1.5113 },
    { "name": "1/16 in"   , "inch": 0.0625, "mm": 1.5875 },
    { "name": "1.6 mm"    , "inch": 0.063 , "mm": 1.6 },
    { "name": "#52"       , "inch": 0.0635, "mm": 1.6129 },
    { "name": "1.7 mm"    , "inch": 0.0669, "mm": 1.7 },
    { "name": "#51"       , "inch": 0.067 , "mm": 1.7018 },
    { "name": "#50"       , "inch": 0.07  , "mm": 1.778 },
    { "name": "1.8 mm"    , "inch": 0.0709, "mm": 1.8 },
    { "name": "#49"       , "inch": 0.073 , "mm": 1.8542 },
    { "name": "1.9 mm"    , "inch": 0.0748, "mm": 1.9 },
    { "name": "#48"       , "inch": 0.076 , "mm": 1.9304 },
    { "name": "5/64 in"   , "inch": 0.0781, "mm": 1.9844 },
    { "name": "#47"       , "inch": 0.0785, "mm": 1.9939 },
    { "name": "2 mm"      , "inch": 0.0787, "mm": 2 },
    { "name": "#46"       , "inch": 0.081 , "mm": 2.0574 },
    { "name": "#45"       , "inch": 0.082 , "mm": 2.0828 },
    { "name": "2.1 mm"    , "inch": 0.0827, "mm": 2.1 },
    { "name": "#44"       , "inch": 0.086 , "mm": 2.1844 },
    { "name": "2.2 mm"    , "inch": 0.0866, "mm": 2.2 },
    { "name": "#43"       , "inch": 0.089 , "mm": 2.2606 },
    { "name": "2.3 mm"    , "inch": 0.0906, "mm": 2.3 },
    { "name": "#42"       , "inch": 0.0935, "mm": 2.3749 },
    { "name": "3/32 in"   , "inch": 0.0938, "mm": 2.3813 },
    { "name": "2.4 mm"    , "inch": 0.0945, "mm": 2.4 },
    { "name": "#41"       , "inch": 0.096 , "mm": 2.4384 },
    { "name": "#40"       , "inch": 0.098 , "mm": 2.4892 },
    { "name": "2.5 mm"    , "inch": 0.0984, "mm": 2.5 },
    { "name": "#39"       , "inch": 0.0995, "mm": 2.5273 },
    { "name": "#38"       , "inch": 0.1015, "mm": 2.5781 },
    { "name": "2.6 mm"    , "inch": 0.1024, "mm": 2.6 },
    { "name": "#37"       , "inch": 0.104 , "mm": 2.6416 },
    { "name": "2.7 mm"    , "inch": 0.1063, "mm": 2.7 },
    { "name": "#36"       , "inch": 0.1065, "mm": 2.7051 },
    { "name": "7/64 in"   , "inch": 0.1094, "mm": 2.7781 },
    { "name": "#35"       , "inch": 0.11  , "mm": 2.794 },
    { "name": "2.8 mm"    , "inch": 0.1102, "mm": 2.8 },
    { "name": "#34"       , "inch": 0.111 , "mm": 2.8194 },
    { "name": "#33"       , "inch": 0.113 , "mm": 2.8702 },
    { "name": "2.9 mm"    , "inch": 0.1142, "mm": 2.9 },
    { "name": "#32"       , "inch": 0.116 , "mm": 2.9464 },
    { "name": "3 mm"      , "inch": 0.1181, "mm": 3 },
    { "name": "#31"       , "inch": 0.12  , "mm": 3.048 },
    { "name": "3.1 mm"    , "inch": 0.1221, "mm": 3.1 },
    { "name": "1/8 in"    , "inch": 0.125 , "mm": 3.175 },
    { "name": "3.2 mm"    , "inch": 0.126 , "mm": 3.2 },
    { "name": "#30"       , "inch": 0.1285, "mm": 3.2639 },
    { "name": "3.3 mm"    , "inch": 0.1299, "mm": 3.3 },
    { "name": "3.4 mm"    , "inch": 0.1339, "mm": 3.4 },
    { "name": "#29"       , "inch": 0.136 , "mm": 3.4544 },
    { "name": "3.5 mm"    , "inch": 0.1378, "mm": 3.5 },
    { "name": "#28"       , "inch": 0.1405, "mm": 3.5687 },
    { "name": "9/64 in"   , "inch": 0.1406, "mm": 3.5719 },
    { "name": "3.6 mm"    , "inch": 0.1417, "mm": 3.6 },
    { "name": "#27"       , "inch": 0.144 , "mm": 3.6576 },
    { "name": "3.7 mm"    , "inch": 0.1457, "mm": 3.7 },
    { "name": "#26"       , "inch": 0.147 , "mm": 3.7338 },
    { "name": "#25"       , "inch": 0.1495, "mm": 3.7973 },
    { "name": "3.8 mm"    , "inch": 0.1496, "mm": 3.8 },
    { "name": "#24"       , "inch": 0.152 , "mm": 3.8608 },
    { "name": "3.9 mm"    , "inch": 0.1535, "mm": 3.9 },
    { "name": "#23"       , "inch": 0.154 , "mm": 3.9116 },
    { "name": "5/32 in"   , "inch": 0.1563, "mm": 3.9688 },
    { "name": "#22"       , "inch": 0.157 , "mm": 3.9878 },
    { "name": "4 mm"      , "inch": 0.1575, "mm": 4 },
    { "name": "#21"       , "inch": 0.159 , "mm": 4.0386 },
    { "name": "#20"       , "inch": 0.161 , "mm": 4.0894 },
    { "name": "4.1 mm"    , "inch": 0.1614, "mm": 4.1 },
    { "name": "4.2 mm"    , "inch": 0.1654, "mm": 4.2 },
    { "name": "#19"       , "inch": 0.166 , "mm": 4.2164 },
    { "name": "4.3 mm"    , "inch": 0.1693, "mm": 4.3 },
    { "name": "#18"       , "inch": 0.1695, "mm": 4.3053 },
    { "name": "11/64 in"  , "inch": 0.1719, "mm": 4.3656 },
    { "name": "#17"       , "inch": 0.173 , "mm": 4.3942 },
    { "name": "4.4 mm"    , "inch": 0.1732, "mm": 4.4 },
    { "name": "#16"       , "inch": 0.177 , "mm": 4.4958 },
    { "name": "4.5 mm"    , "inch": 0.1772, "mm": 4.5 },
    { "name": "#15"       , "inch": 0.18  , "mm": 4.572 },
    { "name": "4.6 mm"    , "inch": 0.1811, "mm": 4.6 },
    { "name": "#14"       , "inch": 0.182 , "mm": 4.6228 },
    { "name": "#13"       , "inch": 0.185 , "mm": 4.699 },
    { "name": "4.7 mm"    , "inch": 0.185 , "mm": 4.7 },
    { "name": "3/16 in"   , "inch": 0.1875, "mm": 4.7625 },
    { "name": "4.8 mm"    , "inch": 0.189 , "mm": 4.8 },
    { "name": "#12"       , "inch": 0.189 , "mm": 4.8006 },
    { "name": "#11"       , "inch": 0.191 , "mm": 4.8514 },
    { "name": "4.9 mm"    , "inch": 0.1929, "mm": 4.9 },
    { "name": "#10"       , "inch": 0.1935, "mm": 4.9149 },
    { "name": "#9"        , "inch": 0.196 , "mm": 4.9784 },
    { "name": "5 mm"      , "inch": 0.1969, "mm": 5 },
    { "name": "#8"        , "inch": 0.199 , "mm": 5.0546 },
    { "name": "5.1 mm"    , "inch": 0.2008, "mm": 5.1 },
    { "name": "#7"        , "inch": 0.201 , "mm": 5.1054 },
    { "name": "13/64 in"  , "inch": 0.2031, "mm": 5.1594 },
    { "name": "#6"        , "inch": 0.204 , "mm": 5.1816 },
    { "name": "5.2 mm"    , "inch": 0.2047, "mm": 5.2 },
    { "name": "#5"        , "inch": 0.2055, "mm": 5.2197 },
    { "name": "5.3 mm"    , "inch": 0.2087, "mm": 5.3 },
    { "name": "#4"        , "inch": 0.209 , "mm": 5.3086 },
    { "name": "5.4 mm"    , "inch": 0.2126, "mm": 5.4 },
    { "name": "#3"        , "inch": 0.213 , "mm": 5.4102 },
    { "name": "5.5 mm"    , "inch": 0.2165, "mm": 5.5 },
    { "name": "7/32 in"   , "inch": 0.2188, "mm": 5.5563 },
    { "name": "5.6 mm"    , "inch": 0.2205, "mm": 5.6 },
    { "name": "#2"        , "inch": 0.221 , "mm": 5.6134 },
    { "name": "5.7 mm"    , "inch": 0.2244, "mm": 5.7 },
    { "name": "#1"        , "inch": 0.228 , "mm": 5.7912 },
    { "name": "5.8 mm"    , "inch": 0.2284, "mm": 5.8 },
    { "name": "5.9 mm"    , "inch": 0.2323, "mm": 5.9 },
    { "name": "A"         , "inch": 0.234 , "mm": 5.9436 },
    { "name": "15/64 in"  , "inch": 0.2344, "mm": 5.9531 },
    { "name": "6 mm"      , "inch": 0.2362, "mm": 6 },
    { "name": "B"         , "inch": 0.238 , "mm": 6.0452 },
    { "name": "6.1 mm"    , "inch": 0.2402, "mm": 6.1 },
    { "name": "C"         , "inch": 0.242 , "mm": 6.1468 },
    { "name": "6.2 mm"    , "inch": 0.2441, "mm": 6.2 },
    { "name": "D"         , "inch": 0.246 , "mm": 6.2484 },
    { "name": "6.3 mm"    , "inch": 0.248 , "mm": 6.3 },
    { "name": "1/4 in"    , "inch": 0.25  , "mm": 6.35 },
    { "name": "E"         , "inch": 0.25  , "mm": 6.35 },
    { "name": "6.4 mm"    , "inch": 0.252 , "mm": 6.4 },
    { "name": "6.5 mm"    , "inch": 0.2559, "mm": 6.5 },
    { "name": "F"         , "inch": 0.257 , "mm": 6.5278 },
    { "name": "6.6 mm"    , "inch": 0.2598, "mm": 6.6 },
    { "name": "G"         , "inch": 0.261 , "mm": 6.6294 },
    { "name": "6.7 mm"    , "inch": 0.2638, "mm": 6.7 },
    { "name": "17/64 in"  , "inch": 0.2656, "mm": 6.7469 },
    { "name": "H"         , "inch": 0.266 , "mm": 6.7564 },
    { "name": "6.8 mm"    , "inch": 0.2677, "mm": 6.8 },
    { "name": "6.9 mm"    , "inch": 0.2717, "mm": 6.9 },
    { "name": "I"         , "inch": 0.272 , "mm": 6.9088 },
    { "name": "7 mm"      , "inch": 0.2756, "mm": 7 },
    { "name": "J"         , "inch": 0.277 , "mm": 7.0358 },
    { "name": "7.1 mm"    , "inch": 0.2795, "mm": 7.1 },
    { "name": "K"         , "inch": 0.281 , "mm": 7.1374 },
    { "name": "9/32 in"   , "inch": 0.2813, "mm": 7.1438 },
    { "name": "7.2 mm"    , "inch": 0.2835, "mm": 7.2 },
    { "name": "7.3 mm"    , "inch": 0.2874, "mm": 7.3 },
    { "name": "L"         , "inch": 0.29  , "mm": 7.366 },
    { "name": "7.4 mm"    , "inch": 0.2913, "mm": 7.4 },
    { "name": "M"         , "inch": 0.295 , "mm": 7.493 },
    { "name": "7.5 mm"    , "inch": 0.2953, "mm": 7.5 },
    { "name": "19/64 in"  , "inch": 0.2969, "mm": 7.5406 },
    { "name": "7.6 mm"    , "inch": 0.2992, "mm": 7.6 },
    { "name": "N"         , "inch": 0.302 , "mm": 7.6708 },
    { "name": "7.7 mm"    , "inch": 0.3032, "mm": 7.7 },
    { "name": "7.8 mm"    , "inch": 0.3071, "mm": 7.8 },
    { "name": "7.9 mm"    , "inch": 0.311 , "mm": 7.9 },
    { "name": "5/16 in"   , "inch": 0.3125, "mm": 7.9375 },
    { "name": "8 mm"      , "inch": 0.315 , "mm": 8 },
    { "name": "O"         , "inch": 0.316 , "mm": 8.0264 },
    { "name": "8.1 mm"    , "inch": 0.3189, "mm": 8.1 },
    { "name": "8.2 mm"    , "inch": 0.3228, "mm": 8.2 },
    { "name": "P"         , "inch": 0.323 , "mm": 8.2042 },
    { "name": "8.3 mm"    , "inch": 0.3268, "mm": 8.3 },
    { "name": "21/64 in"  , "inch": 0.3281, "mm": 8.3344 },
    { "name": "8.4 mm"    , "inch": 0.3307, "mm": 8.4 },
    { "name": "Q"         , "inch": 0.332 , "mm": 8.4328 },
    { "name": "8.5 mm"    , "inch": 0.3347, "mm": 8.5 },
    { "name": "8.6 mm"    , "inch": 0.3386, "mm": 8.6 },
    { "name": "R"         , "inch": 0.339 , "mm": 8.6106 },
    { "name": "8.7 mm"    , "inch": 0.3425, "mm": 8.7 },
    { "name": "11/32 in"  , "inch": 0.3438, "mm": 8.7313 },
    { "name": "8.8 mm"    , "inch": 0.3465, "mm": 8.8 },
    { "name": "S"         , "inch": 0.348 , "mm": 8.8392 },
    { "name": "8.9 mm"    , "inch": 0.3504, "mm": 8.9 },
    { "name": "9.0 mm"    , "inch": 0.3543, "mm": 9 },
    { "name": "T"         , "inch": 0.358 , "mm": 9.0932 },
    { "name": "9.1 mm"    , "inch": 0.3583, "mm": 9.1 },
    { "name": "23/64 in"  , "inch": 0.3594, "mm": 9.1281 },
    { "name": "9.2 mm"    , "inch": 0.3622, "mm": 9.2 },
    { "name": "9.3 mm"    , "inch": 0.3661, "mm": 9.3 },
    { "name": "U"         , "inch": 0.368 , "mm": 9.3472 },
    { "name": "9.4 mm"    , "inch": 0.3701, "mm": 9.4 },
    { "name": "9.5 mm"    , "inch": 0.374 , "mm": 9.5 },
    { "name": "3/8 in"    , "inch": 0.375 , "mm": 9.525 },
    { "name": "V"         , "inch": 0.377 , "mm": 9.5758 },
    { "name": "9.6 mm"    , "inch": 0.378 , "mm": 9.6 },
    { "name": "9.7 mm"    , "inch": 0.3819, "mm": 9.7 },
    { "name": "9.8 mm"    , "inch": 0.3858, "mm": 9.8 },
    { "name": "W"         , "inch": 0.386 , "mm": 9.8044 },
    { "name": "9.9 mm"    , "inch": 0.3898, "mm": 9.9 },
    { "name": "25/64 in"  , "inch": 0.3906, "mm": 9.9219 },
    { "name": "10 mm"     , "inch": 0.3937, "mm": 10 },
    { "name": "X"         , "inch": 0.397 , "mm": 10.0838 },
    { "name": "Y"         , "inch": 0.404 , "mm": 10.2616 },
    { "name": "13/32 in"  , "inch": 0.4063, "mm": 10.3188 },
    { "name": "Z"         , "inch": 0.413 , "mm": 10.4902 },
    { "name": "10.5 mm"   , "inch": 0.4134, "mm": 10.5 },
    { "name": "27/64 in"  , "inch": 0.4219, "mm": 10.7156 },
    { "name": "11 mm"     , "inch": 0.4331, "mm": 11 },
    { "name": "7/16 in"   , "inch": 0.4375, "mm": 11.1125 },
    { "name": "11.5 mm"   , "inch": 0.4528, "mm": 11.5 },
    { "name": "29/64 in"  , "inch": 0.4531, "mm": 11.5094 },
    { "name": "15/32 in"  , "inch": 0.4688, "mm": 11.9063 },
    { "name": "12 mm"     , "inch": 0.4724, "mm": 12 },
    { "name": "31/64 in"  , "inch": 0.4844, "mm": 12.3031 },
    { "name": "12.5 mm"   , "inch": 0.4921, "mm": 12.5 },
    { "name": "1/2 in"    , "inch": 0.5   , "mm": 12.7 },
    { "name": "13 mm"     , "inch": 0.5118, "mm": 13 },
    { "name": "33/64 in"  , "inch": 0.5156, "mm": 13.0969 },
    { "name": "17/32 in"  , "inch": 0.5313, "mm": 13.4938 },
    { "name": "13.5 mm"   , "inch": 0.5315, "mm": 13.5 },
    { "name": "35/64 in"  , "inch": 0.5469, "mm": 13.8906 },
    { "name": "14 mm"     , "inch": 0.5512, "mm": 14 },
    { "name": "9/16 in"   , "inch": 0.5625, "mm": 14.2875 },
    { "name": "14.5 mm"   , "inch": 0.5709, "mm": 14.5 },
    { "name": "37/64 in"  , "inch": 0.5781, "mm": 14.6844 },
    { "name": "15 mm"     , "inch": 0.5906, "mm": 15 },
    { "name": "19/32 in"  , "inch": 0.5938, "mm": 15.0813 },
    { "name": "39/64 in"  , "inch": 0.6094, "mm": 15.4781 },
    { "name": "15.5 mm"   , "inch": 0.6102, "mm": 15.5 },
    { "name": "5/8 in"    , "inch": 0.625 , "mm": 15.875 },
    { "name": "16 mm"     , "inch": 0.6299, "mm": 16 },
    { "name": "41/64 in"  , "inch": 0.6406, "mm": 16.2719 },
    { "name": "16.5 mm"   , "inch": 0.6496, "mm": 16.5 },
    { "name": "21/32 in"  , "inch": 0.6563, "mm": 16.6688 },
    { "name": "17 mm"     , "inch": 0.6693, "mm": 17 },
    { "name": "43/64 in"  , "inch": 0.6719, "mm": 7.0656 },
    { "name": "11/16 in"  , "inch": 0.6875, "mm": 17.4625 },
    { "name": "17.5 mm"   , "inch": 0.689 , "mm": 17.5 },
    { "name": "45/64 in"  , "inch": 0.7031, "mm": 17.8594 },
    { "name": "18 mm"     , "inch": 0.7087, "mm": 18 },
    { "name": "23/32 in"  , "inch": 0.7188, "mm": 18.2563 },
    { "name": "18.5 mm"   , "inch": 0.7284, "mm": 18.5 },
    { "name": "47/64 in"  , "inch": 0.7344, "mm": 18.6531 },
    { "name": "19 mm"     , "inch": 0.748 , "mm": 19 },
    { "name": "3/4 in"    , "inch": 0.75  , "mm": 19.05 },
    { "name": "49/64 in"  , "inch": 0.7656, "mm": 19.4469 },
    { "name": "19.5 mm"   , "inch": 0.7677, "mm": 19.5 },
    { "name": "25/32 in"  , "inch": 0.7813, "mm": 19.8438 },
    { "name": "20 mm"     , "inch": 0.7874, "mm": 20 },
    { "name": "51/64 in"  , "inch": 0.7969, "mm": 20.2406 },
    { "name": "20.5 mm"   , "inch": 0.8071, "mm": 20.5 },
    { "name": "13/16 in"  , "inch": 0.8125, "mm": 20.6375 },
    { "name": "21 mm"     , "inch": 8268  , "mm": 21 },
    { "name": "53/64 in"  , "inch": 0.8281, "mm": 21.0344 },
    { "name": "27/32 in"  , "inch": 0.8438, "mm": 21.4313 },
    { "name": "21.5 mm"   , "inch": 0.8465, "mm": 21.5 },
    { "name": "55/64 in"  , "inch": 0.8594, "mm": 21.8281 },
    { "name": "22 mm"     , "inch": 0.8661, "mm": 22 },
    { "name": "7/8 in"    , "inch": 0.875 , "mm": 22.225 },
    { "name": "22.5 mm"   , "inch": 0.8858, "mm": 22.5 },
    { "name": "57/64 in"  , "inch": 0.8906, "mm": 22.6219 },
    { "name": "23 mm"     , "inch": 0.9055, "mm": 23 },
    { "name": "29/32 in"  , "inch": 0.9063, "mm": 23.0188 },
    { "name": "21/23 in"  , "inch": 0.913 , "mm": 23.1913 },
    { "name": "59/64 in"  , "inch": 0.9219, "mm": 23.4156 },
    { "name": "23.5 mm"   , "inch": 0.9252, "mm": 23.5 },
    { "name": "15/16 in"  , "inch": 0.9375, "mm": 23.8125 },
    { "name": "24 mm"     , "inch": 0.9449, "mm": 24 },
    { "name": "61/64 in"  , "inch": 0.9531, "mm": 24.2094 },
    { "name": "24.5 mm"   , "inch": 0.9646, "mm": 24.5 },
    { "name": "31/32 in"  , "inch": 0.9688, "mm": 24.6063 },
    { "name": "25 mm"     , "inch": 0.9843, "mm": 25 },
    { "name": "63/64 in"  , "inch": 0.9844, "mm": 25.0031 },
    { "name": "1 in"      , "inch": 1     , "mm": 25.4 },
    { "name": "25.5 mm"   , "inch": 1.0039, "mm": 25.5 },
    { "name": "1-1/64 in" , "inch": 1.0156, "mm": 25.7969 },
    { "name": "26 mm"     , "inch": 1.0236, "mm": 26 },
    { "name": "1-1/32 in" , "inch": 1.0313, "mm": 26.1938 },
    { "name": "26.5 mm"   , "inch": 1.0433, "mm": 26.5 },
    { "name": "1-3/64 in" , "inch": 1.0469, "mm": 26.5906 },
    { "name": "1-1/16 in" , "inch": 1.0625, "mm": 26.9875 },
    { "name": "27 mm"     , "inch": 1.063 , "mm": 27 },
    { "name": "1-5/64 in" , "inch": 1.0781, "mm": 27.3844 },
    { "name": "27.5 mm"   , "inch": 1.0827, "mm": 27.5 },
    { "name": "1-3/32 in" , "inch": 1.0938, "mm": 27.7813 },
    { "name": "28 mm"     , "inch": 1.1024, "mm": 28 },
    { "name": "1-7/64 in" , "inch": 1.1094, "mm": 28.1781 },
    { "name": "28.5 mm"   , "inch": 1.1221, "mm": 28.5 },
    { "name": "1-1/8 in"  , "inch": 1.125 , "mm": 28.575 },
    { "name": "1-9/64 in" , "inch": 1.1406, "mm": 28.9719 },
    { "name": "29 mm"     , "inch": 1.1417, "mm": 29 },
    { "name": "1-5/32 in" , "inch": 1.1563, "mm": 29.3688 },
    { "name": "29.5 mm"   , "inch": 1.1614, "mm": 29.5 },
    { "name": "1-11/64 in", "inch": 1.1719, "mm": 29.7656 },
    { "name": "30 mm"     , "inch": 1.1811, "mm": 30 },
    { "name": "1-3/16 in" , "inch": 1.1875, "mm": 30.1625 },
    { "name": "30.5 mm"   , "inch": 1.2008, "mm": 30.5 },
    { "name": "1-13/64 in", "inch": 1.2031, "mm": 30.5594 },
    { "name": "1-7/32 in" , "inch": 1.2188, "mm": 30.9563 },
    { "name": "31 mm"     , "inch": 1.2205, "mm": 31 },
    { "name": "1-15/64 in", "inch": 1.2344, "mm": 31.3531 },
    { "name": "31.5 mm"   , "inch": 1.2402, "mm": 31.5 },
    { "name": "1-1/4 in"  , "inch": 1.25  , "mm": 31.75 },
    { "name": "32 mm"     , "inch": 1.2598, "mm": 32 },
    { "name": "1-17/64 in", "inch": 1.2656, "mm": 32.1469 },
    { "name": "32.5 mm"   , "inch": 1.2795, "mm": 32.5 },
    { "name": "1-9/32 in" , "inch": 1.2813, "mm": 32.5438 },
    { "name": "1-19/64 in", "inch": 1.2969, "mm": 32.9406 },
    { "name": "33 mm"     , "inch": 1.2992, "mm": 33 },
    { "name": "1-5/16 in" , "inch": 1.3125, "mm": 33.3375 },
    { "name": "33.5 mm"   , "inch": 1.3189, "mm": 33.5 },
    { "name": "1-21/64 in", "inch": 1.3281, "mm": 33.7344 },
    { "name": "34 mm"     , "inch": 1.3386, "mm": 34 },
    { "name": "1-11/32 in", "inch": 1.3438, "mm": 34.1313 },
    { "name": "34.5 mm"   , "inch": 1.3583, "mm": 34.5 },
    { "name": "1-23/64 in", "inch": 1.3594, "mm": 34.5281 },
    { "name": "1-3/8 in"  , "inch": 1.375 , "mm": 34.925 },
    { "name": "35 mm"     , "inch": 1.378 , "mm": 35 },
    { "name": "1-25/64 in", "inch": 1.3906, "mm": 35.3219 },
    { "name": "1-3/8 in"  , "inch": 1.375 , "mm": 34.925 },
    { "name": "35 mm"     , "inch": 1.378 , "mm": 35 },
    { "name": "1-25/64 in", "inch": 1.3906, "mm": 35.3219 },
    { "name": "35.5 mm"   , "inch": 1.3976, "mm": 35.5 },
    { "name": "1-13/32 in", "inch": 1.4063, "mm": 35.7188 },
    { "name": "36 mm"     , "inch": 1.4173, "mm": 36 },
    { "name": "1-27/64 in", "inch": 1.4219, "mm": 36.1156 },
    { "name": "36.5 mm"   , "inch": 1.437 , "mm": 36.5 },
    { "name": "1-7/16 in" , "inch": 1.4375, "mm": 36.5125 },
    { "name": "1-29/64 in", "inch": 1.4531, "mm": 36.9094 },
    { "name": "37 mm"     , "inch": 1.4567, "mm": 37 }
  ],
  "endmill": [
    {"name": "1/64",   "inch": 0.015625, "mm": 0.396875},
    {"name": "0.4 mm", "inch": 0.015748, "mm": 0.4},
    {"name": "0.5 mm", "inch": 0.019685, "mm": 0.5},
    {"name": "0.6 mm", "inch": 0.023622, "mm": 0.6},
    {"name": "1/32",   "inch": 0.03125,  "mm": 0.79375},
    {"name": "0.8 mm", "inch": 0.031496, "mm": 0.8},
    {"name": "1 mm",   "inch": 0.039370, "mm": 1.0},
    {"name": "3/64",   "inch": 0.046875, "mm": 1.190625},
    {"name": "1.2 mm", "inch": 0.047244, "mm": 1.2},
    {"name": "1/16",   "inch": 0.0625,   "mm": 1.5875},
    {"name": "1.5 mm", "inch": 0.059055, "mm": 1.5},
    {"name": "5/64",   "inch": 0.078125, "mm": 1.984375},
    {"name": "2 mm",   "inch": 0.078740, "mm": 2.0},
    {"name": "3/32",   "inch": 0.09375,  "mm": 2.38125},
    {"name": "2.5 mm", "inch": 0.098425, "mm": 2.5},
    {"name": "7/64",   "inch": 0.109375, "mm": 2.778125},
    {"name": "3 mm",   "inch": 0.118110, "mm": 3.0},
    {"name": "1/8",    "inch": 0.125,    "mm": 3.175},
    {"name": "3.5 mm", "inch": 0.137795, "mm": 3.5},
    {"name": "9/64",   "inch": 0.140625, "mm": 3.571875},
    {"name": "4 mm",   "inch": 0.157480, "mm": 4.0},
    {"name": "5/32",   "inch": 0.15625,  "mm": 3.96875},
    {"name": "4.5 mm", "inch": 0.177165, "mm": 4.5},
    {"name": "11/64",  "inch": 0.171875, "mm": 4.365625},
    {"name": "3/16",   "inch": 0.1875,   "mm": 4.7625},
    {"name": "5 mm",   "inch": 0.196850, "mm": 5.0},
    {"name": "13/64",  "inch": 0.203125, "mm": 5.159375},
    {"name": "7/32",   "inch": 0.21875,  "mm": 5.55625},
    {"name": "15/64",  "inch": 0.234375, "mm": 5.953125},
    {"name": "6 mm",   "inch": 0.236220, "mm": 6.0},
    {"name": "1/4",    "inch": 0.25,     "mm": 6.35},
    {"name": "7 mm",   "inch": 0.275591, "mm": 7.0},
    {"name": "9/32",   "inch": 0.28125,  "mm": 7.14375},
    {"name": "5/16",   "inch": 0.3125,   "mm": 7.9375},
    {"name": "8 mm",   "inch": 0.314961, "mm": 8.0},
    {"name": "11/32",  "inch": 0.34375,  "mm": 8.73125},
    {"name": "9 mm",   "inch": 0.354331, "mm": 9.0},
    {"name": "3/8",    "inch": 0.375,    "mm": 9.525},
    {"name": "10 mm",  "inch": 0.393701, "mm": 10.0},
    {"name": "7/16",   "inch": 0.4375,   "mm": 11.1125},
    {"name": "11 mm",  "inch": 0.433071, "mm": 11.0},
    {"name": "12 mm",  "inch": 0.472441, "mm": 12.0},
    {"name": "1/2",    "inch": 0.5,      "mm": 12.7},
    {"name": "14 mm",  "inch": 0.551181, "mm": 14.0},
    {"name": "9/16",   "inch": 0.5625,   "mm": 14.2875},
    {"name": "5/8",    "inch": 0.625,    "mm": 15.875},
    {"name": "16 mm",  "inch": 0.629921, "mm": 16.0},
    {"name": "11/16",  "inch": 0.6875,   "mm": 17.4625},
    {"name": "18 mm",  "inch": 0.708661, "mm": 18.0},
    {"name": "3/4",    "inch": 0.75,     "mm": 19.05},
    {"name": "20 mm",  "inch": 0.787402, "mm": 20.0},
    {"name": "7/8",    "inch": 0.875,    "mm": 22.225},
    {"name": "25 mm",  "inch": 0.984252, "mm": 25.0},
    // {"name": "1",      "inch": 1.0,      "mm": 25.4},
    {"name": "1-1/8",  "inch": 1.125,    "mm": 28.575},
    {"name": "1-1/4",  "inch": 1.25,     "mm": 31.75},
    {"name": "32 mm",  "inch": 1.259843, "mm": 32.0},
    {"name": "1-1/2",  "inch": 1.5,      "mm": 38.1},
    {"name": "40 mm",  "inch": 1.574803, "mm": 40.0},
    // {"name": "2",      "inch": 2.0,      "mm": 50.8},
    {"name": "50 mm",  "inch": 1.968504, "mm": 50.0}
  ],
  "tap": [
    { "name": "#0-80"    , "inch": 0.06    , "mm": 1.524  , "tpi": 80    , "pitch": 0.3175 },
    { "name": "#1-64"    , "inch": 0.073   , "mm": 1.8542 , "tpi": 64    , "pitch": 0.396875 },
    { "name": "#1-72"    , "inch": 0.073   , "mm": 1.8542 , "tpi": 72    , "pitch": 0.352778 },
    { "name": "M1.6x0.35", "inch": 0.062992, "mm": 1.6    , "tpi": 72.571, "pitch": 0.35 },
    { "name": "M1.8x0.35", "inch": 0.070866, "mm": 1.8    , "tpi": 72.571, "pitch": 0.35 },
    { "name": "M2x0.4"   , "inch": 0.07874 , "mm": 2.0    , "tpi": 63.5  , "pitch": 0.4 },
    { "name": "#2-56"    , "inch": 0.086   , "mm": 2.1844 , "tpi": 56    , "pitch": 0.453571 },
    { "name": "#2-64"    , "inch": 0.086   , "mm": 2.1844 , "tpi": 64    , "pitch": 0.396875 },
    { "name": "M2.5x0.45", "inch": 0.098425, "mm": 2.5    , "tpi": 56.444, "pitch": 0.45 },
    { "name": "#3-48"    , "inch": 0.099   , "mm": 2.5146 , "tpi": 48    , "pitch": 0.529167 },
    { "name": "#3-56"    , "inch": 0.099   , "mm": 2.5146 , "tpi": 56    , "pitch": 0.453571 },
    { "name": "M3x0.5"   , "inch": 0.11811 , "mm": 3.0    , "tpi": 50.8  , "pitch": 0.5 },
    { "name": "#4-40"    , "inch": 0.112   , "mm": 2.8448 , "tpi": 40    , "pitch": 0.635 },
    { "name": "#4-48"    , "inch": 0.112   , "mm": 2.8448 , "tpi": 48    , "pitch": 0.529167 },
    { "name": "M3.5x0.6" , "inch": 0.137795, "mm": 3.5    , "tpi": 42.333, "pitch": 0.6 },
    { "name": "#5-40"    , "inch": 0.125   , "mm": 3.175  , "tpi": 40    , "pitch": 0.635 },
    { "name": "#5-44"    , "inch": 0.125   , "mm": 3.175  , "tpi": 44    , "pitch": 0.577273 },
    { "name": "M4x0.7"   , "inch": 0.15748 , "mm": 4.0    , "tpi": 36.286, "pitch": 0.7 },
    { "name": "#6-32"    , "inch": 0.138   , "mm": 3.5052 , "tpi": 32    , "pitch": 0.79375 },
    { "name": "#6-40"    , "inch": 0.138   , "mm": 3.5052 , "tpi": 40    , "pitch": 0.635 },
    { "name": "M5x0.8"   , "inch": 0.19685 , "mm": 5.0    , "tpi": 31.75 , "pitch": 0.8 },
    { "name": "#8-32"    , "inch": 0.164   , "mm": 4.1656 , "tpi": 32    , "pitch": 0.79375 },
    { "name": "#8-36"    , "inch": 0.164   , "mm": 4.1656 , "tpi": 36    , "pitch": 0.705556 },
    { "name": "M6x1.0"   , "inch": 0.23622 , "mm": 6.0    , "tpi": 25.4  , "pitch": 1.0 },
    { "name": "#10-24"   , "inch": 0.19    , "mm": 4.826  , "tpi": 24    , "pitch": 1.058333 },
    { "name": "#10-32"   , "inch": 0.19    , "mm": 4.826  , "tpi": 32    , "pitch": 0.79375 },
    { "name": "M7x1.0"   , "inch": 0.275591, "mm": 7.0    , "tpi": 25.4  , "pitch": 1.0 },
    { "name": "#12-24"   , "inch": 0.216   , "mm": 5.4864 , "tpi": 24    , "pitch": 1.058333 },
    { "name": "#12-28"   , "inch": 0.216   , "mm": 5.4864 , "tpi": 28    , "pitch": 0.907143 },
    { "name": "M8x1.0"   , "inch": 0.314961, "mm": 8.0    , "tpi": 25.4  , "pitch": 1.0 },
    { "name": "M8x1.25"  , "inch": 0.314961, "mm": 8.0    , "tpi": 20.32 , "pitch": 1.25 },
    { "name": "1/4-20"   , "inch": 0.25    , "mm": 6.35   , "tpi": 20    , "pitch": 1.27 },
    { "name": "1/4-28"   , "inch": 0.25    , "mm": 6.35   , "tpi": 28    , "pitch": 0.907143 },
    { "name": "M10x1.25" , "inch": 0.393701, "mm": 10.0   , "tpi": 20.32 , "pitch": 1.25 },
    { "name": "M10x1.5"  , "inch": 0.393701, "mm": 10.0   , "tpi": 16.933, "pitch": 1.5 },
    { "name": "5/16-18"  , "inch": 0.3125  , "mm": 7.9375 , "tpi": 18    , "pitch": 1.411111 },
    { "name": "5/16-24"  , "inch": 0.3125  , "mm": 7.9375 , "tpi": 24    , "pitch": 1.058333 },
    { "name": "M12x1.25" , "inch": 0.472441, "mm": 12.0   , "tpi": 20.32 , "pitch": 1.25 },
    { "name": "M12x1.5"  , "inch": 0.472441, "mm": 12.0   , "tpi": 16.933, "pitch": 1.5 },
    { "name": "M12x1.75" , "inch": 0.472441, "mm": 12.0   , "tpi": 14.514, "pitch": 1.75 },
    { "name": "3/8-16"   , "inch": 0.375   , "mm": 9.525  , "tpi": 16    , "pitch": 1.5875 },
    { "name": "3/8-24"   , "inch": 0.375   , "mm": 9.525  , "tpi": 24    , "pitch": 1.058333 },
    { "name": "M14x1.5"  , "inch": 0.551181, "mm": 14.0   , "tpi": 16.933, "pitch": 1.5 },
    { "name": "M14x2.0"  , "inch": 0.551181, "mm": 14.0   , "tpi": 12.7  , "pitch": 2.0 },
    { "name": "7/16-14"  , "inch": 0.4375  , "mm": 11.1125, "tpi": 14    , "pitch": 1.814286 },
    { "name": "7/16-20"  , "inch": 0.4375  , "mm": 11.1125, "tpi": 20    , "pitch": 1.27 },
    { "name": "M16x1.5"  , "inch": 0.629921, "mm": 16.0   , "tpi": 16.933, "pitch": 1.5 },
    { "name": "M16x2.0"  , "inch": 0.629921, "mm": 16.0   , "tpi": 12.7  , "pitch": 2.0 },
    { "name": "1/2-13"   , "inch": 0.5     , "mm": 12.7   , "tpi": 13    , "pitch": 1.953846 },
    { "name": "1/2-20"   , "inch": 0.5     , "mm": 12.7   , "tpi": 20    , "pitch": 1.27 },
    { "name": "M18x1.5"  , "inch": 0.708661, "mm": 18.0   , "tpi": 16.933, "pitch": 1.5 },
    { "name": "M18x2.5"  , "inch": 0.708661, "mm": 18.0   , "tpi": 10.16 , "pitch": 2.5 },
    { "name": "9/16-12"  , "inch": 0.5625  , "mm": 14.2875, "tpi": 12    , "pitch": 2.116667 },
    { "name": "9/16-18"  , "inch": 0.5625  , "mm": 14.2875, "tpi": 18    , "pitch": 1.411111 },
    { "name": "M20x1.5"  , "inch": 0.787402, "mm": 20.0   , "tpi": 16.933, "pitch": 1.5 },
    { "name": "M20x2.5"  , "inch": 0.787402, "mm": 20.0   , "tpi": 10.16 , "pitch": 2.5 },
    { "name": "5/8-11"   , "inch": 0.625   , "mm": 15.875 , "tpi": 11    , "pitch": 2.309091 },
    { "name": "5/8-18"   , "inch": 0.625   , "mm": 15.875 , "tpi": 18    , "pitch": 1.411111 },
    { "name": "M22x1.5"  , "inch": 0.866142, "mm": 22.0   , "tpi": 16.933, "pitch": 1.5 },
    { "name": "M22x2.5"  , "inch": 0.866142, "mm": 22.0   , "tpi": 10.16 , "pitch": 2.5 },
    { "name": "3/4-10"   , "inch": 0.75    , "mm": 19.05  , "tpi": 10    , "pitch": 2.54 },
    { "name": "3/4-16"   , "inch": 0.75    , "mm": 19.05  , "tpi": 16    , "pitch": 1.5875 },
    { "name": "M24x2.0"  , "inch": 0.944882, "mm": 24.0   , "tpi": 12.7  , "pitch": 2.0 },
    { "name": "M24x3.0"  , "inch": 0.944882, "mm": 24.0   , "tpi": 8.467 , "pitch": 3.0 },
    { "name": "7/8-9"    , "inch": 0.875   , "mm": 22.225 , "tpi": 9     , "pitch": 2.822222 },
    { "name": "7/8-14"   , "inch": 0.875   , "mm": 22.225 , "tpi": 14    , "pitch": 1.814286 },
    { "name": "M27x2.0"  , "inch": 1.062992, "mm": 27.0   , "tpi": 12.7  , "pitch": 2.0 },
    { "name": "M27x3.0"  , "inch": 1.062992, "mm": 27.0   , "tpi": 8.467 , "pitch": 3.0 },
    { "name": "1-8"      , "inch": 1.0     , "mm": 25.4   , "tpi": 8     , "pitch": 3.175 },
    { "name": "1-12"     , "inch": 1.0     , "mm": 25.4   , "tpi": 12    , "pitch": 2.116667 },
    { "name": "1-14"     , "inch": 1.0     , "mm": 25.4   , "tpi": 14    , "pitch": 1.814286 },
    { "name": "M30x2.0"  , "inch": 1.181102, "mm": 30.0   , "tpi": 12.7  , "pitch": 2.0 },
    { "name": "M30x3.5"  , "inch": 1.181102, "mm": 30.0   , "tpi": 7.257 , "pitch": 3.5 },
    { "name": "1-1/8-7"  , "inch": 1.125   , "mm": 28.575 , "tpi": 7     , "pitch": 3.628571 },
    { "name": "1-1/8-12" , "inch": 1.125   , "mm": 28.575 , "tpi": 12    , "pitch": 2.116667 },
    { "name": "M33x2.0"  , "inch": 1.299213, "mm": 33.0   , "tpi": 12.7  , "pitch": 2.0 },
    { "name": "M33x3.5"  , "inch": 1.299213, "mm": 33.0   , "tpi": 7.257 , "pitch": 3.5 },
    { "name": "1-1/4-7"  , "inch": 1.25    , "mm": 31.75  , "tpi": 7     , "pitch": 3.628571 },
    { "name": "1-1/4-12" , "inch": 1.25    , "mm": 31.75  , "tpi": 12    , "pitch": 2.116667 },
    { "name": "M36x3.0"  , "inch": 1.417323, "mm": 36.0   , "tpi": 8.467 , "pitch": 3.0 },
    { "name": "M36x4.0"  , "inch": 1.417323, "mm": 36.0   , "tpi": 6.35  , "pitch": 4.0 },
    { "name": "1-3/8-6"  , "inch": 1.375   , "mm": 34.925 , "tpi": 6     , "pitch": 4.233333 },
    { "name": "1-3/8-12" , "inch": 1.375   , "mm": 34.925 , "tpi": 12    , "pitch": 2.116667 },
    { "name": "M39x3.0"  , "inch": 1.535433, "mm": 39.0   , "tpi": 8.467 , "pitch": 3.0 },
    { "name": "M39x4.0"  , "inch": 1.535433, "mm": 39.0   , "tpi": 6.35  , "pitch": 4.0 },
    { "name": "1-1/2-6"  , "inch": 1.5     , "mm": 38.1   , "tpi": 6     , "pitch": 4.233333 },
    { "name": "1-1/2-12" , "inch": 1.5     , "mm": 38.1   , "tpi": 12    , "pitch": 2.116667 },
    { "name": "M42x3.0"  , "inch": 1.653543, "mm": 42.0   , "tpi": 8.467 , "pitch": 3.0 },
    { "name": "M42x4.5"  , "inch": 1.653543, "mm": 42.0   , "tpi": 5.644 , "pitch": 4.5 },
    { "name": "M45x3.0"  , "inch": 1.771654, "mm": 45.0   , "tpi": 8.467 , "pitch": 3.0 },
    { "name": "M45x4.5"  , "inch": 1.771654, "mm": 45.0   , "tpi": 5.644 , "pitch": 4.5 },
    { "name": "M48x3.0"  , "inch": 1.889764, "mm": 48.0   , "tpi": 8.467 , "pitch": 3.0 },
    { "name": "M48x5.0"  , "inch": 1.889764, "mm": 48.0   , "tpi": 5.08  , "pitch": 5.0 }
  ]
}

/**
 Buffer Manual NC commands for processing later
*/
var manualNC = [];
function onManualNC(command, value) {
  // COMMAND_ACTION carries side-effect-only payloads (e.g. SpindleLoadMonitor)
  // that don't emit any NC output; handle inline and don't buffer.
  if (command == COMMAND_ACTION) {
    var parts = String(value).split(":");
    if (parts.length != 2) {
      error(localize("Invalid action command: ") + value);
    }
    if (parts[0].toUpperCase() == "SPINDLELOADMONITOR") {
      loadMonitorVal = parseFloat(parts[1]);
      if (isNaN(loadMonitorVal) || loadMonitorVal < 0) {
        error(localize("Spindle load mointoring requires a valid positive number."));
      }
    }
    return;
  }
  // CUSTOM: buffer every visible Manual NC so it can be emitted by
  // executeManualNC() as its own labeled block (blank line + (operation-comment)
  // header + expanded content) between sections, the same way a real toolpath
  // section is visually delimited. Buffering also keeps the block from landing
  // mid-wrap-up of the previous section (between coolant-off and spindle-stop,
  // or between writeRetract and the new tool call).
  manualNC.push({
    command: command,
    value  : value,
    comment: hasParameter("operation-comment") ? getParameter("operation-comment") : ""
  });
}

/**
 CUSTOM: Drain the buffered Manual NC commands. Each buffered command is emitted
 as its own section-style block: a blank line, a synthetic
 (Manual NC: <Type>) header (so the block stands out and the Manual NC type is
 obvious even when Fusion supplies no operation name), then optionally a
 (<operation-comment>) line if one was captured, then the expanded NC content.
 For comment-like commands (DISPLAY_MESSAGE / PRINT_MESSAGE / COMMENT) the
 headers are skipped, since the command's own output IS a comment.
 Consecutive buffered items sharing the same command type AND same captured
 operation-comment are grouped under one header (e.g. a multi-line
 Pass Through, which Fusion delivers as several COMMAND_PASS_THROUGH calls).
 Items are removed from the buffer as they're drained. Pass a specific command
 to drain only that command type; otherwise everything buffered is drained.
*/
function executeManualNC(command) {
  var lastCmd;
  var lastComment;
  var lastSet = false;
  for (var i = 0; i < manualNC.length; ++i) {
    var item = manualNC[i];
    if (command && command != item.command) {
      continue;
    }
    var sameGroup = lastSet && lastCmd == item.command && lastComment === item.comment;
    if (!sameGroup) {
      writeln("");
      if (!isManualNCCommentLike(item.command)) {
        writeComment("Manual NC: " + manualNCTypeLabel(item.command));
        if (item.comment) {
          writeComment(item.comment);
        }
      }
      lastCmd = item.command;
      lastComment = item.comment;
      lastSet = true;
    }
    expandManualNC(item.command, item.value);
  }
  for (var j = manualNC.length - 1; j >= 0; --j) {
    if (!command || command == manualNC[j].command) {
      manualNC.splice(j, 1);
    }
  }
}

// CUSTOM: pretty type label for the Manual NC header, derived from the engine's
// command string id (e.g. "COMMAND_OPTIONAL_STOP" -> "Optional Stop"). Falls
// back to "Unknown" if the engine doesn't recognize the command.
function manualNCTypeLabel(command) {
  var id = getCommandStringId(command);
  if (!id) {
    return "Unknown";
  }
  if (String(id).indexOf("COMMAND_") == 0) {
    id = String(id).substring(8);
  }
  var parts = String(id).split("_");
  for (var i = 0; i < parts.length; ++i) {
    if (parts[i].length > 0) {
      parts[i] = parts[i].charAt(0) + parts[i].substring(1).toLowerCase();
    }
  }
  return parts.join(" ");
}

// CUSTOM: command ids whose own expanded output is already a comment block, so
// prepending our own "(Manual NC: ...)" header would just be visual noise.
function isManualNCCommentLike(command) {
  var id = getCommandStringId(command);
  return id == "COMMAND_DISPLAY_MESSAGE" ||
         id == "COMMAND_PRINT_MESSAGE" ||
         id == "COMMAND_COMMENT";
}

var gRotationModal = createOutputVariable({
  onchange: function () {
    if (probeVariables.probeAngleMethod == "G68") {
      probeVariables.outputRotationCodes = true;
    }
  }
}, gFormat);

var currentWorkPlaneABC = undefined;
function forceWorkPlane() {
  currentWorkPlaneABC = undefined;
}

function cancelWCSRotation() {
  if (typeof gRotationModal != "undefined" && gRotationModal.getCurrent() == 11) {
    cancelWorkPlane(true);
  }
}

function cancelWorkPlane(force) {
  if (force) {
    gRotationModal.reset();
  }
  if (settings.workPlaneMethod.useTiltedWorkplane) {
    writeFixtureOffset(new Vector(0, 0, 0), true);
  } else {
    writeBlock(gRotationModal.format(10)); // cancel frame
  }
  state.twpIsActive = false;
  machineSimulation({});
}

function setWorkPlane(abc) {
  if (!settings.workPlaneMethod.forceMultiAxisIndexing && is3D() && !machineConfiguration.isMultiAxisConfiguration()) {
    return; // ignore
  }
  var workplaneIsRequired = (currentWorkPlaneABC == undefined) ||
    abcFormat.areDifferent(abc.x, currentWorkPlaneABC.x) ||
    abcFormat.areDifferent(abc.y, currentWorkPlaneABC.y) ||
    abcFormat.areDifferent(abc.z, currentWorkPlaneABC.z);

  writeStartBlocks(workplaneIsRequired, function () {
    writeRetract(Z);
    if (getSetting("retract.homeXY.onIndexing", false)) {
      writeRetract(settings.retract.homeXY.onIndexing);
    }
    if ((state.lengthCompensationActive || state.tcpIsActive) && typeof disableLengthCompensation == "function") {
      disableLengthCompensation(); // cancel tool lenght compensation / TCP prior to output TWP
    }
    if (settings.workPlaneMethod.useTiltedWorkplane) {
      onCommand(COMMAND_UNLOCK_MULTI_AXIS);
      cancelWorkPlane();
      if (machineConfiguration.isMultiAxisConfiguration()) {
        var machineABC = abc.isNonZero() ? (currentSection.isMultiAxis() ? getCurrentDirection() : getWorkPlaneMachineABC(currentSection, false)) : abc;
        // CUSTOM: tombstone rotary WCS offset - keep the physical rotary in sync
        // with the offset already baked into `abc` by defineWorkPlane. Then
        // collapse the (0, 2*PI] marker (which applyTombstoneRotaryOffset uses
        // when natural + offset wraps to exactly 0) back to [0, 2*PI) for the
        // rotary output so positionABC writes `B0` rather than `B360`.
        machineABC = applyTombstoneRotaryOffset(currentSection, machineABC);
        if (tombstoneRotaryCoord >= 0) {
          var mv = [machineABC.x, machineABC.y, machineABC.z];
          mv[tombstoneRotaryCoord] = wrap0to2Pi(mv[tombstoneRotaryCoord]);
          machineABC = new Vector(mv[0], mv[1], mv[2]);
        }
        if (settings.workPlaneMethod.useABCPrepositioning || machineABC.isZero()) {
          positionABC(machineABC, false);
        } else {
          setCurrentABC(machineABC);
        }
      }
      if (abc.isNonZero()) {
        writeFixtureOffset(abc);
      } else if (getProperty("tiltedWorkPlaneMethod", "none") != "G605") {
        currentWorkOffset = undefined;
      }
    } else {
      positionABC(abc, true);
    }
    if (!currentSection.isMultiAxis()) {
      onCommand(COMMAND_LOCK_MULTI_AXIS);
    }
    currentWorkPlaneABC = abc;
  });
}

function writeFixtureOffset(abc, reset) {
  // CUSTOM: tombstone rotary WCS - OO88's PA/PB/PC parameters are the rotation
  // from the WCS's *probed* orientation to the current machine orientation. The
  // macro assumes the WCS was probed at 0 deg on the tombstone rotary axis, but
  // when a tombstone offset is configured each WCS is actually probed at its own
  // home angle: `rank*spacing + initial` deg on the tombstone rotary (the part
  // facing the spindle for that WCS). Subtract that home angle from the rotary
  // coord (wrapping into [0, 2*PI)) so OO88 receives the correct delta. Only
  // applies on non-reset calls; the cancel/reset path keeps PA/PB/PC at 0 to
  // cleanly tear down OO88.
  var oo88Abc = abc;
  if (!reset && tombstoneRotaryCoord >= 0) {
    var rank = tombstoneWCSRank[currentSection.workOffset];
    var spacing = getProperty("tombstoneRotarySpacing");
    var initialDeg = getProperty("tombstoneRotaryInitial") || 0;
    var rankDeg = (rank != undefined && spacing > 0) ? rank * spacing : 0;
    var homeDeg = rankDeg + initialDeg;
    if (homeDeg) {
      var v = [abc.x, abc.y, abc.z];
      v[tombstoneRotaryCoord] = wrap0to2Pi(v[tombstoneRotaryCoord] - toRad(homeDeg));
      oo88Abc = new Vector(v[0], v[1], v[2]);
    }
  }
  // CUSTOM: skip OO88 entirely for probing sections. Each WCS is probed with the
  // tombstone rotated so the part faces the spindle (i.e. at the WCS's own home
  // angle), so the WCS is established in its un-rotated frame. Emitting OO88
  // here would tell the controller "the WCS was probed at B0 but we're now at
  // B<n>" and the probe macros would measure in the wrong place. writeWCS has
  // already emitted G15 H<workOffset> for the operation; nothing else is needed.
  // Leaving state.twpIsActive untouched (early return below the assignment) keeps
  // the next section's cancelWorkPlane from emitting a spurious OO88 reset block.
  if (!reset && isProbeOperation()) {
    return;
  }
  switch (getProperty("tiltedWorkPlaneMethod", "none")) {
  case "OO88":
    if (!state.twpIsActive && abc.isZero()) {
      return;
    }
    if (oo88Abc.isZero()) {
      state.twpIsActive = false
      gMotionModal.reset()
      return
    }
    var pX = reset ? 0 : currentSection.workOrigin.x
    var pY = reset ? 0 : currentSection.workOrigin.y
    var pZ = reset ? 0 : currentSection.workOrigin.z
    writeBlock(
      "CALL OO88",
      "XX=" + xyzFormat.format(pX),
      "YY=" + xyzFormat.format(pY),
      "ZZ=" + xyzFormat.format(pZ),
      conditional(machineConfiguration.isMachineCoordinate(2), "CC=" + abcFormat.format(oo88Abc.z)),
      conditional(machineConfiguration.isMachineCoordinate(1), "BB=" + abcFormat.format(oo88Abc.y)),
      conditional(machineConfiguration.isMachineCoordinate(0), "AA=" + abcFormat.format(oo88Abc.x)),
      "SBB=0",
      wcsPH(currentSection.workOffset), // CUSTOM: tokenized for Continuous-pallet WCS increment
      "PP=" + xyzFormat.format(fixtureOffsetWCS) // reserved fixture offset - never incremented
    );
    var wcs = abc.isZero() ? currentSection.workOffset : fixtureOffsetWCS
    // CUSTOM: only the part work offset is tokenized; the reserved fixtureOffsetWCS stays literal.
    writeBlock(gFormat.format(G.WCS_SELECT), (wcs == fixtureOffsetWCS ? hFormat.format(wcs) : wcsH(wcs)), "(Temp WCS# " + wcs + ")");
    break;
  case "G605":
    if (abc.isZero()) {
      if (state.twpIsActive) {
        writeBlock(gRotationModal.format(604));
        writeBlock(gFormat.format(G.WCS_SELECT), wcsH(currentSection.workOffset)); // CUSTOM: tokenized for pallet increment
      }
    } else {
      gRotationModal.reset();
      writeBlock(gRotationModal.format(605), wcsH(currentSection.workOffset), "Q" + fixtureOffsetWCS, // CUSTOM: tokenized for pallet increment
        conditional(rotaryOffsetWCS != 0, "R" + rotaryOffsetWCS));
    }
    break;
  }
  state.twpIsActive = abc.isNonZero();
  gMotionModal.reset();
}

function getToolOffsetCode(type) {
  var offset;
  if (getProperty("centerPointOutput") && tool.type == TOOL_MILLING_END_BALL && tcp.isSupportedByOperation) {
    offset = "B";
  } else if (getProperty("offsetCode") == "toolOffset") {
    offset = offsetFormat.format(type == "length" ? tool.lengthOffset : tool.diameterOffset);
  } else {
    offset = getProperty("offsetCode");
  }
  return (type == "length" ? "H" : "D") + offset;
}

function setSpindleLoadMonitor(enable, insertToolCall) {
  if (enable) { // enable spindle load monitoring
    if (insertToolCall || forceSpindleSpeed || isSpindleSpeedDifferent()) {
      if (loadMonitorVal > 0 && tool.type != TOOL_PROBE) {
        writeBlock(mFormat.format(M.LOAD_MONITOR_ON), "VSLNO=1");
        writeBlock(loadMonitorOutput.format(loadMonitorVal));
      }
    }
  } else { // disable spindle load monitoring
    if (loadMonitorOutput.getCurrent() != 0) {
      writeBlock(mFormat.format(M.LOAD_MONITOR_OFF));
    }
  }
}

/**
 * Writes the initial positioning procedure for a section to get to the start position of the toolpath.
 * @param {Vector} position The initial position to move to
 * @param {boolean} isRequired true: Output full positioning, false: Output full positioning in optional state or output simple positioning only
 * @param {String} codes1 Allows to add additional code to the first positioning line
 * @param {String} codes2 Allows to add additional code to the second positioning line (if applicable)
 * @example
  var myVar1 = formatWords("T" + tool.number, currentSection.wcs);
  var myVar2 = getCoolantCodes(tool.coolant);
  writeInitialPositioning(initialPosition, isRequired, myVar1, myVar2);
*/
function writeInitialPositioning(position, isRequired, codes1, codes2) {
  var motionCode = {single:0, multi:0};
  switch (highFeedMapping) {
  case HIGH_FEED_MAP_ANY:
    motionCode = {single:1, multi:1}; // map all rapid traversals to high feed
    break;
  case HIGH_FEED_MAP_MULTI:
    motionCode = {single:0, multi:1}; // map rapid traversal along more than one axis to high feed
    break;
  }
  var feed = (highFeedMapping != HIGH_FEED_NO_MAPPING) ? getFeed(highFeedrate) : "";
  var hOffset = getSetting("outputToolLengthOffset", true) ? getToolOffsetCode("length") : "";
  var additionalCodes = [formatWords(codes1), formatWords(codes2)];

  forceModals(gMotionModal);
  writeStartBlocks(isRequired, function() {
    var modalCodes = formatWords(gAbsIncModal.format(G.ABSOLUTE), gPlaneModal.format(G.PLANE_XY));
    if (typeof disableLengthCompensation == "function") {
      disableLengthCompensation(!isRequired); // cancel tool length compensation prior to enabling it, required when switching G43/G43.4 modes
    }

    if (machineConfiguration.isHeadConfiguration()) { // head/head head/table kinematics
      cancelTransformation();
      var machineABC = currentSection.isMultiAxis() ? defineWorkPlane(currentSection, false) : getWorkPlaneMachineABC(currentSection, false);
      machineConfiguration.setToolLength(getSetting("workPlaneMethod.compensateToolLength", false) ? getBodyLength(currentSection.getTool()) : 0); // define the tool length for head adjustments
      var mode = currentSection.isOptimizedForMachine() ? TCP_XYZ_OPTIMIZED : TCP_XYZ;
      var globalPosition = getGlobalPosition(currentSection.getInitialPosition());
      var machinePosition = machineConfiguration.getOptimizedPosition(globalPosition, machineABC, mode, OPTIMIZE_BOTH, true);
      var prePosition = (currentSection.isOptimizedForMachine() || currentSection.isMultiAxis()) ? position :
        (settings.workPlaneMethod.useTiltedWorkplane && !tcp.isSupportedByMachine) ? machinePosition : globalPosition;

      cancelWorkPlane();
      positionABC(machineABC);
      if ((getSetting("workPlaneMethod.useTiltedWorkplane", false) && tcp.isSupportedByMachine && getCurrentDirection().isNonZero()) || tcp.isSupportedByOperation) {
        writeBlock(getOffsetCode(true), hOffset); // force TCP for prepositioning although the operation may not require it
      }
      writeBlock(modalCodes, gMotionModal.format(motionCode.multi), xOutput.format(prePosition.x), yOutput.format(prePosition.y), feed, additionalCodes[0]);
      machineSimulation({x:prePosition.x, y:prePosition.y});
      var lengthComp = state.lengthCompensationActive ? {code:undefined, hOffset:undefined} : {code:getOffsetCode(), hOffset:hOffset};
      writeBlock(modalCodes, gMotionModal.format(motionCode.single), lengthComp.code, zOutput.format(prePosition.z), lengthComp.hOffset, additionalCodes[1]);
      machineSimulation({z:prePosition.z});

      if (!currentSection.isMultiAxis()) {
        if (state.tcpIsActive && !tcp.isSupportedByOperation && typeof disableLengthCompensation == "function") {
          disableLengthCompensation();
        }
        if (getSetting("workPlaneMethod.useTiltedWorkplane", false) && getCurrentDirection().isNonZero()) {
          var saveRetractedState = [state.retractedX, state.retractedY, state.retractedZ];
          state.retractedX = state.retractedY = state.retractedZ = true; // set retracted states to true to avoid retraction
          defineWorkPlane(currentSection, true); // apply workplane for the operation if TWP is supported
          [state.retractedX, state.retractedY, state.retractedZ] = saveRetractedState; // restore retracted states
        }
        if (!state.lengthCompensationActive) {
          writeBlock(modalCodes, gMotionModal.format(motionCode.multi), xOutput.format(position.x), yOutput.format(position.y));
          machineSimulation({x:position.x, y:position.y});
          writeBlock(modalCodes, gMotionModal.format(motionCode.single), getOffsetCode(), zOutput.format(position.z), hOffset);
          machineSimulation({z:position.z});
        }
      }
      forceFeed();
    } else {
      // multi axis prepositioning with TWP
      if (currentSection.isMultiAxis() && getSetting("workPlaneMethod.prepositionWithTWP", true) && getSetting("workPlaneMethod.useTiltedWorkplane", false) &&
        tcp.isSupportedByOperation && getCurrentDirection().isNonZero()) {
        var W = machineConfiguration.isMultiAxisConfiguration() ? machineConfiguration.getOrientation(getCurrentDirection()) :
          Matrix.getOrientationFromDirection(getCurrentDirection());
        var prePosition = W.getTransposed().multiply(position);
        var angles = getCurrentABC();
        setWorkPlane(angles);
        writeBlock(modalCodes, gMotionModal.format(motionCode.multi), xOutput.format(prePosition.x), yOutput.format(prePosition.y), feed, additionalCodes[0]);
        machineSimulation({x:prePosition.x, y:prePosition.y});
        cancelWorkPlane();
        writeBlock(getOffsetCode(), hOffset, additionalCodes[1]); // omit Z-axis output is desired
        forceAny(); // required to output XYZ coordinates in the following line
      } else {
        writeBlock(modalCodes, gMotionModal.format(motionCode.multi), xOutput.format(position.x), yOutput.format(position.y), feed, additionalCodes[0]);
        machineSimulation({x:position.x, y:position.y});
        writeBlock(gMotionModal.format(motionCode.single), getOffsetCode(), zOutput.format(position.z), hOffset, additionalCodes[1]);
        machineSimulation(tcp.isSupportedByOperation ? {x:position.x, y:position.y, z:position.z} : {z:position.z});
      }
    }
    forceModals(gMotionModal);
    if (isRequired) {
      additionalCodes = []; // clear additionalCodes buffer
    }
  });

  validate(!validateLengthCompensation || state.lengthCompensationActive, "Tool length compensation is not active."); // make sure that lenght compensation is enabled
  if (!isRequired) { // simple positioning
    var modalCodes = formatWords(gAbsIncModal.format(G.ABSOLUTE), gPlaneModal.format(G.PLANE_XY));
    forceXYZ();
    if (!state.retractedZ && xyzFormat.getResultingValue(getCurrentPosition().z) < xyzFormat.getResultingValue(position.z)) {
      writeBlock(modalCodes, gMotionModal.format(motionCode.single), zOutput.format(position.z), feed);
      machineSimulation({z:position.z});
    }
    writeBlock(modalCodes, gMotionModal.format(motionCode.multi), xOutput.format(position.x), yOutput.format(position.y), feed, additionalCodes);
    machineSimulation({x:position.x, y:position.y});
  }
  if (machineConfiguration.isMultiAxisConfiguration() && !currentSection.isMultiAxis()) {
    onCommand(COMMAND_LOCK_MULTI_AXIS);
  }
}

Matrix.getOrientationFromDirection = function (ijk) {
  var forward = ijk;
  var unitZ = new Vector(0, 0, 1);
  var W;
  if (Math.abs(Vector.dot(forward, unitZ)) < 0.5) {
    var imX = Vector.cross(forward, unitZ).getNormalized();
    W = new Matrix(imX, Vector.cross(forward, imX), forward);
  } else {
    var imX = Vector.cross(new Vector(0, 1, 0), forward).getNormalized();
    W = new Matrix(imX, Vector.cross(forward, imX), forward);
  }
  return W;
};

function skipNLines(n) {
  setProperty("showSequenceNumbers", "true"); // force sequence numbers to be output
  if (sequenceNumber == undefined) {
    sequenceNumber = getProperty("sequenceNumberStart");
  }
  var sequenceNumberStart = typeof inspectionVariables !== "undefined" ? inspectionVariables.saveSequenceNumbers.start : 0;
  if (sequenceNumberStart > sequenceNumber) {
    error(subst(localize(
      "The sequence number to be output exceeds the maximum sequence number value of '%1'" + EOL +
      "Exceeding the limit will cause the program to fail when using inspection and/or live connection due to the use of the GOTO statements." + EOL +
      "Solutions:" + EOL +
        "- set property '%2' to 'No'" + EOL +
        "- set property '%3' to a lower value" + EOL +
        "- disable property '%4'" + EOL +
        "- modify setting 'maximumSequenceNumber' within your postprocessor to the maximum supported value" + EOL +
        "- split the program into smaller sections."
    ),
    settings.maximumSequenceNumber, properties.showSequenceNumbers.title, properties.sequenceNumberIncrement.title, properties.useLiveConnection.title));
  }
  return ("N" + (n * getProperty("sequenceNumberIncrement") + sequenceNumber));
}

function writeToolCheckStart() {
  var tools = getToolTable();
  if (getProperty("toolLifeMonitor") && tools.getNumberOfTools() > 0) {
    for (var i = 0; i < tools.getNumberOfTools(); ++i) {
      var tool = tools.getTool(i);
      writeComment(subst("T%1 Tool check subprogram call", toolFormat.format(tool.number)));
      writeBlock("VC198=", xyzFormat.format(tool.diameter), formatComment("CAM ToolDiameter"));
      writeBlock("VC199=", xyzFormat.format(tool.bodyLength), formatComment("CAM ToolLength"));
      writeBlock("VC200=", toolFormat.format(tool.number), formatComment("CAM ToolNumber"));
      writeBlock("CALL OCHCK");
    }
  }
}

function writeToolCheckEnd() {
  if (getProperty("toolLifeMonitor")) {
    setProperty("showSequenceNumbers", "false");
    // Macro variables and logic to be used by the controller for tool life monitoring
    writeln("");
    writeComment("################## Tool Check SUB PROGRAM ##################");
    writeln("");
    writeln("OCHCK");
    writeComment("VC200 Tool Number");
    writeComment("VC199 Tool Length");
    writeComment("VC198 Tool Diameter");
    writeBlock("VC195 = 0", formatComment("reset variable"));
    writeln("");
    writeBlock("VC195 = VTPNO[VC200]");
    writeln("");
    writeBlock("VC194 = VC199 + 1", formatComment("upper tool length limit"));
    writeBlock("VC193 = VC199 - 1", formatComment("lower tool Length limit"));
    writeBlock("VC192 = VC198 * 1.05", formatComment("upper tool radius limit"));
    writeBlock("VC191 = VC198 * 0.95", formatComment("lower tool radius limit"));
    writeln("");
    writeBlock("IF [VTOHT[VC200,10001] LT VC194]", skipNLines(3));
    writeBlock("VUACM[1]='TOOL LONG'");
    writeBlock("VDOUT[992]=1");
    writeln("");
    writeBlock("IF [VTOHT[VC200,10001] GT VC193]", skipNLines(3));
    writeBlock("VUACM[1]='TOOL SHORT'");
    writeBlock("VDOUT[992]=1");
    writeln("");
    writeBlock("IF [VTODT[[VC200,10001]] LT VC192]", skipNLines(3));
    writeBlock("VUACM[1]='T DIA LARGE'");
    writeBlock("VDOUT[992]=1");
    writeln("");
    writeBlock("IF [VTODT[[VC200,10001]] GT VC191]", skipNLines(3));
    writeBlock("VUACM[1]='T DIA SMALL'");
    writeBlock("VDOUT[992]=1");
    writeln("");
    writeBlock("RTS");
    setProperty("showSequenceNumbers", saveShowSequenceNumbers);
  }
}

function getProgramName() {
  if (programName) {
    if (programName.length > 4) {
      warning(subst(localize("Program name truncated to '%1' characters."), 4));
      programName = programName.substring(0, 4);
    }
    programName = String(programName).toUpperCase();
    if (!isSafeText(programName, "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789")) {
      error(localize("Program name contains invalid character(s)."));
    }
    if (programName[0] == "O") {
      warning(localize("Using reserved program name."));
    }
    return programName;
  } else {
    error(localize("Program name has not been specified."));
  }
  return undefined;
}

/**
  Outputs the Rotary axis direction code.
*/
function getRotaryDirectionCode(abc) {
  if (machineConfiguration.getNumberOfAxes() != 4) {
    return "";
  }
  var axis = machineConfiguration.getAxisU().getCoordinate();
  if (getProperty("useTableDirectionCodes")) {
    var outputs = [aOutput, bOutput, cOutput];
    var delta = outputs[axis].getResultingValue(abc.getCoordinate(axis)) -
      outputs[axis].getResultingValue(getCurrentABC().getCoordinate(axis));
    var pi = outputs[axis].getResultingValue(Math.PI);
    // M15/M16: table rotation direction codes. Left as raw numbers - which one is
    // CW vs CCW on this machine is unconfirmed (M16 here is the negative-delta branch).
    if (((delta < 0) && (delta > -pi)) || (delta > pi)) {
      return rotaryAxisDirectionModal.format(16);
    } else if (abcFormat.getResultingValue(delta) != 0) {
      return rotaryAxisDirectionModal.format(15);
    }
  }
  return "";
}

function setCAS(mode) {
  if (getProperty("useCAS")) {
    var code = casModal.format(mode ? M.CAS_ON : M.CAS_OFF);
    writeBlock(code ? formatWords(code, formatComment(mode ? "ENABLE CAS" : "DISABLE CAS")) : "");
  }
}

var toolLengthCompOutput = createOutputVariable({control : CONTROL_FORCE,
  onchange: function() {
    state.tcpIsActive = toolLengthCompOutput.getCurrent() == 169;
    state.lengthCompensationActive = toolLengthCompOutput.getCurrent() == 56 || state.tcpIsActive;
  }
}, gFormat);

function getOffsetCode(forceTCP) {
  if (!getSetting("outputToolLengthCompensation", true) && toolLengthCompOutput.isEnabled()) {
    state.lengthCompensationActive = true; // always assume that length compensation is active
    toolLengthCompOutput.disable();
  }
  var offsetCode = 56;
  if (tcp.isSupportedByOperation || forceTCP) {
    offsetCode = 169;
  }
  return toolLengthCompOutput.format(offsetCode);
}

function disableLengthCompensation(force) {
  if (state.lengthCompensationActive || force) {
    if (force) {
      toolLengthCompOutput.reset();
    }
    if (!getSetting("allowCancelTCPBeforeRetracting", false)) {
      validate(state.retractedZ, "Cannot cancel tool length compensation if the machine is not fully retracted.");
    }
    writeBlock(toolLengthCompOutput.format(state.tcpIsActive ? 170 : 53)); // G53 is the cancel tool length offset command
  }
}

function onDwell(seconds) {
  var maxValue = 99999.999;
  if (seconds > maxValue) {
    warning(subst(localize("Dwelling time of '%1' exceeds the maximum value of '%2' in operation '%3'"), seconds, maxValue, getParameter("operation-comment", "")));
  }
  seconds = clamp(0.001, seconds, maxValue);
  // unit is set in the machine
  writeBlock(gFormat.format(G.DWELL), "F" + secFormat.format(seconds));
}

// Returns the RPM capped to the effective maximum (pure, no side effects).
// Precedence: machine configuration > maximumSpindleRPM property > no limit.
function getEffectiveSpindleRPM(rpm) {
  var machineMax = machineConfiguration.getMaximumSpindleSpeed();
  var propMax = getProperty("maximumSpindleRPM");
  var maxRPM = (machineMax > 0) ? machineMax : (propMax > 0 ? propMax : 0);
  return (maxRPM > 0 && rpm > maxRPM) ? maxRPM : rpm;
}

// Returns the capped RPM and updates spindleSpeedScale for use in getFeed().
function applyMaxSpindleRPM(rpm) {
  var effective = getEffectiveSpindleRPM(rpm);
  spindleSpeedScale = (rpm > 0) ? (effective / rpm) : 1;
  return effective;
}

// CUSTOM: SFM comment -- returns a formatted "(SFM: <n>)" comment for the spindle speed
// line, converting tool.diameter to inches if the post is running in MM mode.
// Returns "" when diameter is zero (e.g. chamfer/engrave) or RPM is zero.
function getSpindleSFMComment(rpm) {
  var effRPM = getEffectiveSpindleRPM(rpm);
  if (!tool || tool.diameter <= 0 || effRPM <= 0) { return ""; }
  var diaInch = (unit == MM) ? tool.diameter / 25.4 : tool.diameter;
  return formatComment("SFM: " + Math.round(Math.PI * diaInch * effRPM / 12));
}

function onSpindleSpeed(spindleSpeed) {
  writeBlock(sOutput.format(applyMaxSpindleRPM(spindleSpeed)), getSpindleSFMComment(spindleSpeed));
}

// CUSTOM: feed per rev - called by Fusion when feed mode changes (e.g. entering a per-rev drilling section);
// returning true tells Fusion this post handles G95 natively so it doesn't pre-convert feeds.
function onFeedMode(mode) {
  sectionFeedMode = mode;
  writeBlock(gFeedModeModal.format(mode == FEED_PER_REVOLUTION ? 95 : 94));
  forceFeed();
  return true;
}

function onCycle() {
  writeBlock(gPlaneModal.format(G.PLANE_XY));
  if (isProbeOperation()) {
    xOutput.setPrefix("PX=");
    yOutput.setPrefix("PY=");
    zOutput.setPrefix("PZ=");
    feedOutput.setPrefix("PF=");
  }
}

function onCyclePoint(x, y, z) {
  if (isInspectionOperation()) {
    if (typeof inspectionCycleInspect == "function") {
      inspectionCycleInspect(cycle, x, y, z);
      return;
    } else {
      cycleNotSupported();
    }
  } else if (isProbeOperation()) {
    writeProbeCycle(cycle, x, y, z);
  } else {
    writeDrillCycle(cycle, x, y, z);
  }
}

function onCycleEnd() {
  if (isProbeOperation()) {
    zOutput.reset();
    gMotionModal.reset();
    // CUSTOM: Renishaw O9901 cycles return the probe to the start Z themselves; skip the
    // O9810 protected retract for ported cycle types.
    if (!(getProperty("useRenishawProbing") && isRenishawProbeCycle(cycleType))) {
      writeBlock(settings.probing.macroCall + 9810, zOutput.format(cycle.retract)); // protected retract move
    }
    xOutput.setPrefix("X");
    yOutput.setPrefix("Y");
    zOutput.setPrefix("Z");
    feedOutput.setPrefix("F");
  } else {
    if (subprogramsAreSupported() && subprogramState.cycleSubprogramIsActive) {
      subprogramEnd();
    }
    if (!cycleExpanded) {
      gMotionModal.reset();
      zOutput.reset();
      writeBlock(gMotionModal.format(G.RAPID), zOutput.format(getCurrentPosition().z)); // avoid spindle stop
      gCycleModal.reset();
    // writeBlock(gCycleModal.format(80)); // not good since it stops spindle
    }
  }
}

// CUSTOM: a drilling cycle running in polar (radial) mode on a multi-axis section.
// Used to decide whether cycle points must be expanded through getPolarPosition().
function isPolarMultiAxis() {
  return (currentSection.getPolarMode && currentSection.getPolarMode() != POLAR_MODE_OFF) && currentSection.isMultiAxis();
}

function getCommonCycle(x, y, z, r, c) {
  forceXYZ(); // force xyz on first drill hole of any cycle
  if (isPolarMultiAxis()) {
    var polarPosition = getPolarPosition(x, y, z);
    return [xOutput.format(polarPosition.first.x), yOutput.format(polarPosition.first.y), zOutput.format(polarPosition.first.z),
      aOutput.format(polarPosition.second.x), bOutput.format(polarPosition.second.y), cOutput.format(polarPosition.second.z),
      "R" + xyzFormat.format(r)];
  } else {
    if (subprogramsAreSupported() && subprogramState.incrementalMode) {
      zOutput.format(c);
      return [xOutput.format(x), yOutput.format(y),
        "Z" + xyzFormat.format(z - r),
        "R" + xyzFormat.format(r - c)];
    } else {
      return [xOutput.format(x), yOutput.format(y),
        zOutput.format(z),
        "R" + xyzFormat.format(r)];
    }
  }
}

// CUSTOM: shared scaffolding for the canned drilling cycles. Every cycle type
// emits the same G71 clearance line followed by a single cycle block: the plane,
// an optional retract mode (G98/G99), the cycle G-code, the common X/Y/Z/R words,
// the type-specific extra words, and the trailing M53. Only the G-code, retract
// mode and extra words differ between types, so the switch in writeDrillCycle is
// reduced to computing just those. `cycle` is the kernel-global cycle record.
// retractMode 0 means "no retract-mode word" (conditional() collapses to "").
function emitCanned(gCode, retractMode, g71, commonArgs, extraWords) {
  writeBlock(gFormat.format(G.CYCLE_CLEARANCE), g71);
  writeBlock(
    gPlaneModal.format(G.PLANE_XY),
    conditional(retractMode != 0, gRetractModal.format(retractMode)),
    gCycleModal.format(gCode),
    commonArgs,
    extraWords,
    mFormat.format(M.CYCLE_RETURN_SPECIFIED) // M53: fixed-cycle return to the specified (G71) level
  );
}

function writeDrillCycle(cycle, x, y, z) {
  if (!isSameDirection(machineConfiguration.getSpindleAxis(), getForwardDirection(currentSection))) {
    expandCyclePoint(x, y, z);
    return;
  }
  if (isFirstCyclePoint()) {
    // return to initial Z which is clearance plane and set absolute mode
    repositionToCycleClearance(cycle, x, y, z);
    // CUSTOM: feed per rev - emit G95 when the operation uses per-rev feeds; feedrate arrives in native units.
    // currentSection.feedMode reflects the setting when Fusion honors FPR for the cycle type. For TAPPING,
    // Fusion may convert the feed to per-min (feedMode then reports per-min) even when the operator checked
    // "feed per revolution" - but the operation's own setting survives as the tool_useFeedPerRevolution
    // parameter. Tapping cycles derive F from thread pitch, so treating them as per-rev is always safe.
    var _perRev = (currentSection.feedMode == FEED_PER_REVOLUTION);
    writeBlock(gFeedModeModal.format(_perRev ? G.FEED_PER_REV : G.FEED_PER_MIN));
    // Native vs. RPM-scaled feed: per-rev feeds pass through, per-min feeds scale with the capped spindle.
    function scaleFeed(rate) { return _perRev ? rate : rate * spindleSpeedScale; }
    // Dwell as a "P<ms>" word, or "" when there is no dwell.
    function pWordMs() { return conditional(P > 0, "P" + milliFormat.format(P)); }
    // The common X/Y/Z/R cycle words. Called lazily (only by the canned cases, not
    // the expanded default path) because getCommonCycle() has side effects -
    // forceXYZ() and xyz formatting - that must NOT run for an expanded cycle.
    function cc() { return getCommonCycle(x, y, z, cycle.retract, cycle.clearance); }
    var F = scaleFeed(cycle.feedrate);
    var P = !cycle.dwell ? 0 : clamp(1, cycle.dwell * 1000, 99999999); // in milliseconds
    // Format the G71 clearance word once, unconditionally, before the switch. This
    // call mutates z71Output's modal state, which the expanded (default) path also
    // relies on, so it must run for every cycle type.
    var g71 = z71Output.format(cycle.clearance);
    switch (cycleType) {
    case "drilling":
      emitCanned(G.CYCLE_DRILL, 0, g71, cc(), [feedOutput.format(F)]);
      break;
    case "counter-boring":
      emitCanned(G.CYCLE_COUNTERBORE, 0, g71, cc(), [pWordMs(), feedOutput.format(F)]);
      break;
    case "chip-breaking":
      if (cycle.accumulatedDepth < cycle.depth) {
        emitCanned(G.CYCLE_PECK, 0, g71, cc(), [pWordMs(),
          "I" + xyzFormat.format(cycle.incrementalDepth),
          "J" + xyzFormat.format(cycle.accumulatedDepth),
          feedOutput.format(F)]);
      } else {
        emitCanned(G.CYCLE_CHIPBREAK, 0, g71, cc(), ["Q" + xyzFormat.format(cycle.incrementalDepth),
          pWordMs(), feedOutput.format(F)]);
      }
      break;
    case "deep-drilling":
      emitCanned(G.CYCLE_PECK, 0, g71, cc(), ["Q" + xyzFormat.format(cycle.incrementalDepth),
        pWordMs(), feedOutput.format(F)]);
      break;
    case "tapping":
    case "left-tapping":
    case "right-tapping":
      // Hand + useG284 pick the G-code: LH always G74; RH G284 or G84 per property.
      if (!F) { F = tool.getTappingFeedrate(); }
      emitCanned((tool.type == TOOL_TAP_LEFT_HAND) ? G.CYCLE_TAP_LH : (getProperty("useG284") ? G.CYCLE_TAP_SYNC : G.CYCLE_TAP),
        0, g71, cc(), [feedOutput.format(F)]);
      break;
    case "tapping-with-chip-breaking":
    case "left-tapping-with-chip-breaking":
    case "right-tapping-with-chip-breaking":
      if (!F) { F = tool.getTappingFeedrate(); }
      emitCanned((tool.type == TOOL_TAP_LEFT_HAND ? G.CYCLE_TAP_CHIP_LH : G.CYCLE_TAP_CHIP), 0, g71, cc(), [
        conditional(P > 0, "P" + secFormat.format(P / 1000.0)),
        "I" + xyzFormat.format(cycle.incrementalDepth), // cutting depth per peck
        "J" + xyzFormat.format(cycle.accumulatedDepth), // accumulated depth (J=0 treated same as J=I by control)
        "K" + xyzFormat.format(cycle.chipBreakDistance), // retract amount
        "F" + pitchFormat.format(_perRev ? tool.getThreadPitch() : F), // for G95 F is pitch, for G94 F is pitch*spindle rpm
        sOutput.format(applyMaxSpindleRPM(spindleSpeed)),
        "E0" // spindle position
      ]);
      forceFeed();
      break;
    case "fine-boring":
      // TAG: use I/J for shift
      emitCanned(G.CYCLE_FINE_BORE, 0, g71, cc(), ["Q" + xyzFormat.format(cycle.shift), pWordMs(), feedOutput.format(F)]);
      break;
    case "back-boring":
      // TAG: use I/J for shift
      var dx = (gPlaneModal.getCurrent() == G.PLANE_YZ) ? cycle.backBoreDistance : 0;
      var dy = (gPlaneModal.getCurrent() == G.PLANE_ZX) ? cycle.backBoreDistance : 0;
      var dz = (gPlaneModal.getCurrent() == G.PLANE_XY) ? cycle.backBoreDistance : 0;
      emitCanned(G.CYCLE_BACK_BORE, G.RETRACT_INITIAL, g71, getCommonCycle(x - dx, y - dy, z - dz, cycle.bottom, cycle.clearance),
        ["Q" + xyzFormat.format(cycle.shift), pWordMs(), feedOutput.format(F)]);
      break;
    case "reaming":
      var FA = scaleFeed(cycle.retractFeedrate);
      emitCanned(G.CYCLE_REAM, 0, g71, cc(), [pWordMs(), feedOutput.format(F),
        conditional(FA != F, "FA=" + feedFormat.format(FA))]);
      break;
    case "stop-boring":
      emitCanned(G.CYCLE_STOP_BORE, 0, g71, cc(), [pWordMs(), feedOutput.format(F)]);
      if (getProperty("dwellAfterStop") > 0) {
        onDwell(getProperty("dwellAfterStop")); // make sure spindle reaches full spindle speed
      }
      break;
    case "boring":
      var FA = scaleFeed(cycle.retractFeedrate);
      emitCanned(G.CYCLE_BORE, 0, g71, cc(), [pWordMs(), feedOutput.format(F),
        conditional(FA != F, "FA=" + feedFormat.format(FA))]);
      break;
    default:
      expandCyclePoint(x, y, z);
    }
    if (subprogramsAreSupported()) {
      // place cycle operation in subprogram
      handleCycleSubprogram(new Vector(x, y, z), new Vector(0, 0, 0), false);
      if (subprogramState.incrementalMode) { // set current position to clearance height
        setCyclePosition(cycle.clearance);
      }
    }
  } else {
    if (cycleExpanded) {
      expandCyclePoint(x, y, z);
    } else {
      if (!xyzFormat.areDifferent(x, xOutput.getCurrent()) &&
          !xyzFormat.areDifferent(y, yOutput.getCurrent()) &&
          !xyzFormat.areDifferent(z, zOutput.getCurrent())) {
        switch (gPlaneModal.getCurrent()) {
        case G.PLANE_XY:
          xOutput.reset(); // at least one axis is required
          break;
        case G.PLANE_ZX:
          zOutput.reset(); // at least one axis is required
          break;
        case G.PLANE_YZ:
          yOutput.reset(); // at least one axis is required
          break;
        }
      }
      if (subprogramsAreSupported() && subprogramState.incrementalMode) { // set current position to retract height
        setCyclePosition(cycle.retract);
      }
      if (isPolarMultiAxis()) {
        var polarPosition = getPolarPosition(x, y, z);
        setCurrentPositionAndDirection(polarPosition);
        writeBlock(xOutput.format(polarPosition.first.x), yOutput.format(polarPosition.first.y), zOutput.format(polarPosition.first.z),
          aOutput.format(polarPosition.second.x), bOutput.format(polarPosition.second.y), cOutput.format(polarPosition.second.z));
      } else {
        writeBlock(xOutput.format(x), yOutput.format(y), zOutput.format(z));
      }
      if (subprogramsAreSupported() && subprogramState.incrementalMode) { // set current position to clearance height
        setCyclePosition(cycle.clearance);
      }
    }
  }
}

/** Convert approach to sign. */
function approach(value) {
  validate((value == "positive") || (value == "negative"), "Invalid approach.");
  return (value == "positive") ? 1 : -1;
}

function protectedProbeMove(_cycle, x, y, z) {
  var _x = xOutput.format(x);
  var _y = yOutput.format(y);
  var _z = zOutput.format(z);
  var macroCall = settings.probing.macroCall;
  if (_z && z >= getCurrentPosition().z) {
    writeBlock(macroCall + 9810, _z, getFeed(cycle.feedrate)); // protected positioning move
  }
  if (_x || _y) {
    writeBlock(macroCall + 9810, _x, _y, getFeed(highFeedrate)); // protected positioning move
  }
  if (_z && z < getCurrentPosition().z) {
    writeBlock(macroCall + 9810, _z, getFeed(cycle.feedrate)); // protected positioning move
  }
}

// CUSTOM: Renishaw — cycle types handled by the O9901 macro family. When
// 'useRenishawProbing' is enabled, these cycles skip the standard O9810 leading
// and trailing protected moves because the O9901 macro positions and retracts the
// probe internally.
function isRenishawProbeCycle(type) {
  switch (type) {
  case "probing-x":
  case "probing-y":
  case "probing-z":
  case "probing-x-wall":
  case "probing-y-wall":
  case "probing-x-channel":
  case "probing-y-channel":
  case "probing-xy-circular-hole":
  case "probing-xy-circular-boss":
  case "probing-xy-rectangular-boss":
    return true;
  }
  return false;
}

function writeProbeCycle(cycle, x, y, z) {
  if (isProbeOperation()) {
    if (!settings.workPlaneMethod.useTiltedWorkplane && !isSameDirection(currentSection.workPlane.forward, new Vector(0, 0, 1))) {
      if (!settings.probing.allowIndexingWCSProbing && currentSection.strategy == "probe") {
        error(localize("Updating WCS / work offset using probing is only supported by the CNC in the WCS frame."));
      }
    }
    if (printProbeResults()) {
      inspectionFileOpen();
      writeProbingToolpathInformation(z - cycle.depth + tool.diameter / 2);
      inspectionWriteCADTransform();
      inspectionWriteWorkplaneTransform();
      if (typeof inspectionWriteVariables == "function") {
        inspectionVariables.pointNumber += 1;
      }
      inspectionFileClose();
    }
    // CUSTOM: Renishaw — skip the leading O9810 protected entry for cycles handled by
    // the O9901 macro family (the macro positions the probe itself).
    if (!(getProperty("useRenishawProbing") && isRenishawProbeCycle(cycleType))) {
      protectedProbeMove(cycle, x, y, z);
    }
  }

  var macroCall = settings.probing.macroCall;

  // CUSTOM: every Renishaw O9901 probing branch rapids Z to a safe height, then
  // issues a single "CALL O9901 PM=<mode> ... PS=<workOffset>" macro call. This
  // helper holds that shared shape; callers pass the Z rapid target and the
  // mode-specific middle arguments (PM=, PA/PD/PW/PE=...). The trailing PS= work
  // offset word is always appended. writeBlock flattens the argument arrays.
  function renishaw9901(zRapid, midArgs) {
    gMotionModal.reset();
    writeBlock(gMotionModal.format(G.RAPID), "Z" + xyzFormat.format(zRapid));
    writeBlock([macroCall + 9901].concat(midArgs).concat(["PS=" + probeWCSFormat.format(currentSection.probeWorkOffset)]));
  }

  switch (cycleType) {
  case "probing-x":
    // CUSTOM: Renishaw O9901 PM=1 single-surface X probe.
    if (getProperty("useRenishawProbing")) {
      renishaw9901(z - cycle.depth, ["PM=1", "PA=" + integerFormat.format(approach(cycle.approach1) * 1)]);
      break;
    }
    protectedProbeMove(cycle, x, y, z - cycle.depth);
    writeBlock(
      macroCall + 9811,
      "PX=" + xyzFormat.format(x + approach(cycle.approach1) * (cycle.probeClearance + tool.diameter / 2)),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-y":
    // CUSTOM: Renishaw O9901 PM=1 single-surface Y probe.
    if (getProperty("useRenishawProbing")) {
      renishaw9901(z - cycle.depth, ["PM=1", "PA=" + integerFormat.format(approach(cycle.approach1) * 2)]);
      break;
    }
    protectedProbeMove(cycle, x, y, z - cycle.depth);
    writeBlock(
      macroCall + 9811,
      "PY=" + xyzFormat.format(y + approach(cycle.approach1) * (cycle.probeClearance + tool.diameter / 2)),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-z":
    // CUSTOM: Renishaw O9901 PM=1 single-surface Z probe (Z-minus only).
    if (getProperty("useRenishawProbing")) {
      renishaw9901(z - cycle.depth + cycle.probeClearance, ["PM=1", "PA=-3"]);
      break;
    }
    protectedProbeMove(cycle, x, y, Math.min(z - cycle.depth + cycle.probeClearance, cycle.retract));
    writeBlock(
      macroCall + 9811,
      "PZ=" + xyzFormat.format(z - cycle.depth),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-x-wall":
    // CUSTOM: Renishaw O9901 PM=5 X-wall macro. Stay above the wall; PW is the
    // incremental Z plunge from the start position to the measurement depth (negative).
    if (getProperty("useRenishawProbing")) {
      renishaw9901(z, ["PM=5", "PA=1", "PD=" + xyzFormat.format(cycle.width1), "PW=" + xyzFormat.format(-cycle.depth)]);
      break;
    }
    protectedProbeMove(cycle, x, y, z);
    writeBlock(
      macroCall + 9812,
      "PX=" + xyzFormat.format(cycle.width1),
      "PZ=" + xyzFormat.format(z - cycle.depth),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      "PR=" + xyzFormat.format(cycle.probeClearance),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-y-wall":
    // CUSTOM: Renishaw O9901 PM=5 Y-wall macro. Stay above the wall; PW is the
    // incremental Z plunge from the start position to the measurement depth (negative).
    if (getProperty("useRenishawProbing")) {
      renishaw9901(z, ["PM=5", "PA=2", "PD=" + xyzFormat.format(cycle.width1), "PW=" + xyzFormat.format(-cycle.depth)]);
      break;
    }
    protectedProbeMove(cycle, x, y, z);
    writeBlock(
      macroCall + 9812,
      "PY=" + xyzFormat.format(cycle.width1),
      "PZ=" + xyzFormat.format(z - cycle.depth),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      "PR=" + xyzFormat.format(cycle.probeClearance),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-x-channel":
    // CUSTOM: Renishaw O9901 PM=4 X-channel (web) macro. Drop Z into the channel,
    // then call with PA=1 (X axis) and the nominal channel width.
    if (getProperty("useRenishawProbing")) {
      renishaw9901(z - cycle.depth, ["PM=4", "PA=1", "PD=" + xyzFormat.format(cycle.width1)]);
      break;
    }
    protectedProbeMove(cycle, x, y, z - cycle.depth);
    writeBlock(
      macroCall + 9812,
      "PX=" + xyzFormat.format(cycle.width1),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      // not required "R" + xyzFormat.format(cycle.probeClearance),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-x-channel-with-island":
    protectedProbeMove(cycle, x, y, z);
    writeBlock(
      macroCall + 9812,
      "PX=" + xyzFormat.format(cycle.width1),
      "PZ=" + xyzFormat.format(z - cycle.depth),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      "PR=" + xyzFormat.format(-cycle.probeClearance),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-y-channel":
    // CUSTOM: Renishaw O9901 PM=4 Y-channel (web) macro. Drop Z into the channel,
    // then call with PA=2 (Y axis) and the nominal channel width.
    if (getProperty("useRenishawProbing")) {
      renishaw9901(z - cycle.depth, ["PM=4", "PA=2", "PD=" + xyzFormat.format(cycle.width1)]);
      break;
    }
    protectedProbeMove(cycle, x, y, z - cycle.depth);
    writeBlock(
      macroCall + 9812,
      "PY=" + xyzFormat.format(cycle.width1),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      // not required "R" + xyzFormat.format(cycle.probeClearance),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-y-channel-with-island":
    protectedProbeMove(cycle, x, y, z);
    writeBlock(
      macroCall + 9812,
      "PY=" + xyzFormat.format(cycle.width1),
      zOutput.format(z - cycle.depth),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      "PR=" + xyzFormat.format(-cycle.probeClearance),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-xy-circular-boss":
    // CUSTOM: Renishaw O9901 PM=3 circular-boss macro. Stay above the boss; PW is the
    // incremental Z plunge from the start position to the measurement depth (negative).
    if (getProperty("useRenishawProbing")) {
      renishaw9901(z, ["PM=3", "PD=" + xyzFormat.format(cycle.width1), "PW=" + xyzFormat.format(-cycle.depth)]);
      break;
    }
    protectedProbeMove(cycle, x, y, z);
    writeBlock(
      macroCall + 9814,
      "PD=" + xyzFormat.format(cycle.width1),
      "PZ=" + xyzFormat.format(z - cycle.depth),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      "PR=" + xyzFormat.format(cycle.probeClearance),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-xy-circular-partial-boss":
    protectedProbeMove(cycle, x, y, z);
    writeBlock(
      macroCall + 9823,
      "PA=" + xyzFormat.format(cycle.partialCircleAngleA),
      "PB=" + xyzFormat.format(cycle.partialCircleAngleB),
      "PC=" + xyzFormat.format(cycle.partialCircleAngleC),
      "PD=" + xyzFormat.format(cycle.width1),
      "PZ=" + xyzFormat.format(z - cycle.depth),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      "PR=" + xyzFormat.format(cycle.probeClearance),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-xy-circular-hole":
    // CUSTOM: Renishaw O9901 PM=2 circular-hole probe. Rapid to the hole center XY,
    // drop Z to measurement depth, then issue the macro with the nominal diameter.
    if (getProperty("useRenishawProbing")) {
      renishaw9901(z - cycle.depth, ["PM=2", "PD=" + xyzFormat.format(cycle.width1)]);
      break;
    }
    protectedProbeMove(cycle, x, y, z - cycle.depth);
    writeBlock(
      macroCall + 9814,
      "PD=" + xyzFormat.format(cycle.width1),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      // not required "R" + xyzFormat.format(cycle.probeClearance),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-xy-circular-partial-hole":
    protectedProbeMove(cycle, x, y, z - cycle.depth);
    writeBlock(
      macroCall + 9823,
      "PA=" + xyzFormat.format(cycle.partialCircleAngleA),
      "PB=" + xyzFormat.format(cycle.partialCircleAngleB),
      "PC=" + xyzFormat.format(cycle.partialCircleAngleC),
      "PD=" + xyzFormat.format(cycle.width1),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-xy-circular-hole-with-island":
    protectedProbeMove(cycle, x, y, z);
    writeBlock(
      macroCall + 9814,
      "PZ=" + xyzFormat.format(z - cycle.depth),
      "PD=" + xyzFormat.format(cycle.width1),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      "PR=" + xyzFormat.format(-cycle.probeClearance),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-xy-circular-partial-hole-with-island":
    protectedProbeMove(cycle, x, y, z);
    writeBlock(
      macroCall + 9823,
      "PZ=" + xyzFormat.format(z - cycle.depth),
      "PA=" + xyzFormat.format(cycle.partialCircleAngleA),
      "PB=" + xyzFormat.format(cycle.partialCircleAngleB),
      "PC=" + xyzFormat.format(cycle.partialCircleAngleC),
      "PD=" + xyzFormat.format(cycle.width1),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      "PR=" + xyzFormat.format(-cycle.probeClearance),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-xy-rectangular-hole":
    protectedProbeMove(cycle, x, y, z - cycle.depth);
    writeBlock(
      macroCall + 9812,
      "PX=" + xyzFormat.format(cycle.width1),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      // not required "R" + xyzFormat.format(-cycle.probeClearance),
      getProbingArguments(cycle, true)
    );
    writeBlock(
      macroCall + 9812,
      "PY=" + xyzFormat.format(cycle.width2),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      // not required "R" + xyzFormat.format(-cycle.probeClearance),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-xy-rectangular-boss":
    // CUSTOM: Renishaw O9901 PM=11 boss-probe macro. Rapid to the start position above the
    // boss, then issue a single call with X/Y widths and an incremental Z plunge.
    if (getProperty("useRenishawProbing")) {
      renishaw9901(z, ["PM=11", "PD=" + xyzFormat.format(cycle.width1), "PE=" + xyzFormat.format(cycle.width2), "PW=" + xyzFormat.format(-cycle.depth)]);
      break;
    }
    protectedProbeMove(cycle, x, y, z);
    writeBlock(
      macroCall + 9812,
      "PZ=" + xyzFormat.format(z - cycle.depth),
      "PX=" + xyzFormat.format(cycle.width1),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      "PR=" + xyzFormat.format(cycle.probeClearance),
      getProbingArguments(cycle, true)
    );
    writeBlock(
      macroCall + 9812,
      "PZ=" + xyzFormat.format(z - cycle.depth),
      "PY=" + xyzFormat.format(cycle.width2),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      "PR=" + xyzFormat.format(cycle.probeClearance),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-xy-rectangular-hole-with-island":
    protectedProbeMove(cycle, x, y, z);
    writeBlock(
      macroCall + 9812,
      "PZ=" + xyzFormat.format(z - cycle.depth),
      "PX=" + xyzFormat.format(cycle.width1),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      "PR=" + xyzFormat.format(-cycle.probeClearance),
      getProbingArguments(cycle, true)
    );
    writeBlock(
      macroCall + 9812,
      "PZ=" + xyzFormat.format(z - cycle.depth),
      "PY=" + xyzFormat.format(cycle.width2),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      "PR=" + xyzFormat.format(-cycle.probeClearance),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-xy-inner-corner":
  case "probing-xy-outer-corner":
    // Inner (O9815) and outer (O9816) corner macros are identical apart from the macro number.
    var cornerX = x + approach(cycle.approach1) * (cycle.probeClearance + tool.diameter / 2);
    var cornerY = y + approach(cycle.approach2) * (cycle.probeClearance + tool.diameter / 2);
    var cornerI = 0;
    var cornerJ = 0;
    if (cycle.probeSpacing !== undefined) {
      cornerI = cycle.probeSpacing;
      cornerJ = cycle.probeSpacing;
    }
    if ((cornerI != 0) && (cornerJ != 0)) {
      if (currentSection.strategy == "probe") {
        setProbeAngleMethod();
        probeVariables.compensationXY = "X=VS75 Y=VS76";
      }
    }
    protectedProbeMove(cycle, x, y, z - cycle.depth);
    writeBlock(
      macroCall + (cycleType == "probing-xy-inner-corner" ? 9815 : 9816), xOutput.format(cornerX), yOutput.format(cornerY),
      conditional(cornerI != 0, "PI=" + xyzFormat.format(cornerI)),
      conditional(cornerJ != 0, "PJ=" + xyzFormat.format(cornerJ)),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      getProbingArguments(cycle, true)
    );
    break;
  case "probing-x-plane-angle":
  case "probing-y-plane-angle":
    // X and Y plane-angle (O9843) differ only in the probed axis word and the
    // default nominal angle (90 deg for X, 0 deg for Y).
    var planeIsX = (cycleType == "probing-x-plane-angle");
    protectedProbeMove(cycle, x, y, z - cycle.depth);
    writeBlock(
      macroCall + 9843,
      planeIsX ?
        "PX=" + xyzFormat.format(x + approach(cycle.approach1) * (cycle.probeClearance + tool.diameter / 2)) :
        "PY=" + xyzFormat.format(y + approach(cycle.approach1) * (cycle.probeClearance + tool.diameter / 2)),
      "PD=" + xyzFormat.format(cycle.probeSpacing),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      "PA=" + xyzFormat.format(cycle.nominalAngle != undefined ? cycle.nominalAngle : (planeIsX ? 90 : 0)),
      getProbingArguments(cycle, false)
    );
    if (currentSection.strategy == "probe") {
      setProbeAngleMethod();
      probeVariables.compensationXY = "X" + xyzFormat.format(0) + " Y" + xyzFormat.format(0);
    }
    break;
  case "probing-xy-pcd-hole":
  case "probing-xy-pcd-boss":
    // Hole and boss PCD (O9819) differ only in the Z-position word (PK vs PZ) and
    // the boss-only PR clearance word.
    var pcdIsBoss = (cycleType == "probing-xy-pcd-boss");
    protectedProbeMove(cycle, x, y, z);
    writeBlock(
      macroCall + 9819,
      "PA=" + xyzFormat.format(cycle.pcdStartingAngle),
      "PB=" + xyzFormat.format(cycle.numberOfSubfeatures),
      "PC=" + xyzFormat.format(cycle.widthPCD),
      "PD=" + xyzFormat.format(cycle.widthFeature),
      (pcdIsBoss ? "PZ=" : "PK=") + xyzFormat.format(z - cycle.depth),
      "PQ=" + xyzFormat.format(cycle.probeOvertravel),
      conditional(pcdIsBoss, "PR=" + xyzFormat.format(cycle.probeClearance)),
      getProbingArguments(cycle, false)
    );
    if (cycle.updateToolWear) {
      error(localize("Action -Update Tool Wear- is not supported with this cycle."));
    }
    break;
  }
}

function getProbingArguments(cycle, updateWCS) {
  var outputWCSCode = updateWCS && currentSection.strategy == "probe";
  var probeOutputWorkOffset = currentSection.probeWorkOffset;
  if (outputWCSCode) {
    validate(probeOutputWorkOffset <= 100, "Work offset is out of range.");
    var nextWorkOffset = hasNextSection() ? getNextSection().workOffset == 0 ? 1 : getNextSection().workOffset : -1;
    if (probeOutputWorkOffset == nextWorkOffset) {
      currentWorkOffset = undefined;
    }
  }
  return [
    (cycle.angleAskewAction == "stop-message" ? "PB=" + xyzFormat.format(cycle.toleranceAngle ? cycle.toleranceAngle : 0) : undefined),
    ((cycle.updateToolWear && cycle.toolWearErrorCorrection < 100) ? "PF=" + xyzFormat.format(cycle.toolWearErrorCorrection ? cycle.toolWearErrorCorrection / 100 : 100) : undefined),
    (cycle.wrongSizeAction == "stop-message" ? "PH=" + xyzFormat.format(cycle.toleranceSize ? cycle.toleranceSize : 0) : undefined),
    (cycle.outOfPositionAction == "stop-message" ? "PM=" + xyzFormat.format(cycle.tolerancePosition ? cycle.tolerancePosition : 0) : undefined),
    ((cycle.updateToolWear && cycleType == "probing-z") ? "PT=" + xyzFormat.format(cycle.toolLengthOffset) : undefined),
    ((cycle.updateToolWear && cycleType !== "probing-z") ? "PT=" + xyzFormat.format(cycle.toolDiameterOffset) : undefined),
    (cycle.updateToolWear ? "PV=" + xyzFormat.format(cycle.toolWearUpdateThreshold ? cycle.toolWearUpdateThreshold : 0) : undefined),
    (cycle.printResults ? "PW=" + xyzFormat.format(1 + cycle.incrementComponent) : undefined), // 1 for advance feature, 2 for reset feature count and advance component number. first reported result in a program should use W2.
    conditional(outputWCSCode, "PS=" + probeWCSFormat.format(probeOutputWorkOffset))
  ];
}

function printProbeResults() {
  return currentSection.getParameter("printResults", 0) == 1;
}

/** Output rotation offset based on angular probing cycle. */
function setProbeAngle() {
  if (probeVariables.outputRotationCodes) {
    var probeOutputWorkOffset = currentSection.probeWorkOffset;
    validate(probeOutputWorkOffset <= 6, "Angular Probing only supports work offsets 1-6.");
    if (probeVariables.probeAngleMethod == "G68" && (Vector.diff(currentSection.getGlobalInitialToolAxis(), new Vector(0, 0, 1)).length > 1e-4)) {
      error(localize("You cannot use multi axis toolpaths while G11 Rotation is in effect."));
    }
    var validateWorkOffset = false;
    switch (probeVariables.probeAngleMethod) {
    case "G68":
      gRotationModal.reset();
      gAbsIncModal.reset();
      writeBlock(
        gPlaneModal.format(G.PLANE_XY), gAbsIncModal.format(G.ABSOLUTE), gRotationModal.format(11),
        probeVariables.compensationXY, "P=VS84"
      );
      validateWorkOffset = true;
      break;
    case "AXIS_ROT":
      var param = "VZOFC[" + probeOutputWorkOffset + "]";
      writeBlock("VC84=VS84");
      writeBlock(param + " = " + param + " + VC84");
      forceWorkPlane(); // force workplane to rotate ABC in order to apply rotation offsets
      currentWorkOffset = undefined; // force WCS output to make use of updated parameters
      validateWorkOffset = true;
      break;
    default:
      error(localize("Angular Probing is not supported for this machine configuration."));
    }
    if (validateWorkOffset) {
      for (var i = currentSection.getId(); i < getNumberOfSections(); ++i) {
        if (getSection(i).workOffset != currentSection.workOffset) {
          error(localize("WCS offset cannot change while using angle rotation compensation."));
        }
      }
    }
    probeVariables.outputRotationCodes = false;
  }
}

validate(settings.probing, "Setting 'probing' is required but not defined.");
var probeVariables = {
  outputRotationCodes: false, // determines if it is required to output rotation codes
  compensationXY     : undefined,
  probeAngleMethod   : undefined,
  rotaryTableAxis    : -1
};

function onLinear(_x, _y, _z, feed) {
  var x = xOutput.format(_x);
  var y = yOutput.format(_y);
  var z = zOutput.format(_z);
  if (x || y || z) {
    // CUSTOM: rapid retract for break-through drilling. Fusion expands this
    // cycle as a linear move to cycle.retract followed by a rapid move to
    // cycle.clearance; only replace the feed-rate-controlled move.
    if (getProperty("rapidBreakThroughRetract") && cycleExpanded &&
        typeof cycleType != "undefined" && cycleType == "break-through-drilling" &&
        !xyzFormat.areDifferent(_z, cycle.retract)) {
      writeBlock(gMotionModal.format(G.RAPID), x, y, z);
      forceFeed();
      return;
    }
    if (pendingRadiusCompensation >= 0) {
      pendingRadiusCompensation = -1;
      writeBlock(gPlaneModal.format(G.PLANE_XY));
      switch (radiusCompensation) {
      case RADIUS_COMPENSATION_LEFT:
        writeBlock(gMotionModal.format(G.LINEAR), gFormat.format(G.COMP_LEFT), x, y, z, getToolOffsetCode("diameter"), getFeed(feed));
        break;
      case RADIUS_COMPENSATION_RIGHT:
        writeBlock(gMotionModal.format(G.LINEAR), gFormat.format(G.COMP_RIGHT), x, y, z, getToolOffsetCode("diameter"), getFeed(feed));
        break;
      default:
        writeBlock(gMotionModal.format(G.LINEAR), gFormat.format(G.COMP_CANCEL), x, y, z, getFeed(feed));
      }
    } else {
      writeBlock(gMotionModal.format(G.LINEAR), x, y, z, getFeed(feed));
    }
  }
}

function onRapid5D(_x, _y, _z, _a, _b, _c) {
  if (!currentSection.isOptimizedForMachine()) {
    error(localize("This post configuration has not been customized for 5-axis simultaneous toolpath."));
  }
  if (pendingRadiusCompensation >= 0) {
    error(localize("Radius compensation mode cannot be changed at rapid traversal."));
  }
  var xyz = adjustXYZForBallCutter(new Vector(_x, _y, _z), new Vector(_a, _b, _c));
  var x = xOutput.format(xyz.x);
  var y = yOutput.format(xyz.y);
  var z = zOutput.format(xyz.z);
  var a = aOutput.format(_a);
  var b = bOutput.format(_b);
  var c = cOutput.format(_c);
  var m = getRotaryDirectionCode(new Vector(_a, _b, _c));
  if (x || y || z || a || b || c) {
    writeBlock(gMotionModal.format(G.RAPID), x, y, z, a, b, c, m);
    forceFeed();
  }
}

function adjustXYZForBallCutter(xyz, abc) {
  if (getProperty("centerPointOutput") && tool.type == TOOL_MILLING_END_BALL) {
    var toolAxis = machineConfiguration.getDirection(new Vector(abc));
    toolAxis.multiply(tool.cornerRadius);
    xyz = Vector.sum(xyz, toolAxis);
  }
  return xyz;
}

function onLinear5D(_x, _y, _z, _a, _b, _c, feed, feedMode) {
  if (!currentSection.isOptimizedForMachine()) {
    error(localize("This post configuration has not been customized for 5-axis simultaneous toolpath."));
  }
  if (pendingRadiusCompensation >= 0) {
    error(localize("Radius compensation cannot be activated/deactivated for 5-axis move."));
  }
  var xyz = adjustXYZForBallCutter(new Vector(_x, _y, _z), new Vector(_a, _b, _c));
  var x = xOutput.format(xyz.x);
  var y = yOutput.format(xyz.y);
  var z = zOutput.format(xyz.z);
  var a = aOutput.format(_a);
  var b = bOutput.format(_b);
  var c = cOutput.format(_c);

  if (feedMode == FEED_INVERSE_TIME) {
    forceFeed();
  }
  var f = feedMode == FEED_INVERSE_TIME ? inverseTimeOutput.format(feed) : getFeed(feed);
  var fMode = feedMode == FEED_INVERSE_TIME ? G.FEED_INVERSE_TIME : G.FEED_PER_MIN;

  var m = getRotaryDirectionCode(new Vector(_a, _b, _c));
  if (x || y || z || a || b || c) {
    writeBlock(gFeedModeModal.format(fMode), gMotionModal.format(G.LINEAR), x, y, z, a, b, c, f, m);
  } else if (f) {
    if (getNextRecord().isMotion()) { // try not to output feed without motion
      forceFeed(); // force feed on next line
    } else {
      writeBlock(gFeedModeModal.format(fMode), gMotionModal.format(G.LINEAR), f);
    }
  }
}

function onCircular(clockwise, cx, cy, cz, x, y, z, feed) {
  if (pendingRadiusCompensation >= 0) {
    error(localize("Radius compensation cannot be activated/deactivated for a circular move."));
  }
  if (isFullCircle()) {
    if (isHelical()) {
      linearize(tolerance);
      return;
    }
    switch (getCircularPlane()) {
    case PLANE_XY:
      writeBlock(gPlaneModal.format(G.PLANE_XY), gMotionModal.format(clockwise ? G.CW : G.CCW), iOutput.format(circularOffset.x), jOutput.format(circularOffset.y), getFeed(feed));
      break;
    case PLANE_ZX:
      writeBlock(gPlaneModal.format(G.PLANE_ZX), gMotionModal.format(clockwise ? G.CW : G.CCW), iOutput.format(circularOffset.x), kOutput.format(circularOffset.z), getFeed(feed));
      break;
    case PLANE_YZ:
      writeBlock(gPlaneModal.format(G.PLANE_YZ), gMotionModal.format(clockwise ? G.CW : G.CCW), jOutput.format(circularOffset.y), kOutput.format(circularOffset.z), getFeed(feed));
      break;
    default:
      linearize(tolerance);
    }
  } else {
    // helical motion is supported for all 3 planes
    // the feedrate along plane normal is - (helical height/arc length * feedrate)
    switch (getCircularPlane()) {
    case PLANE_XY:
      writeBlock(
        gPlaneModal.format(G.PLANE_XY), gMotionModal.format(clockwise ? G.CW : G.CCW),
        xOutput.format(x), yOutput.format(y), zOutput.format(z),
        iOutput.format(circularOffset.x), jOutput.format(circularOffset.y), getFeed(feed));
      break;
    case PLANE_ZX:
      writeBlock(
        gPlaneModal.format(G.PLANE_ZX), gMotionModal.format(clockwise ? G.CW : G.CCW),
        xOutput.format(x), yOutput.format(y), zOutput.format(z),
        iOutput.format(circularOffset.x), kOutput.format(circularOffset.z), getFeed(feed));
      break;
    case PLANE_YZ:
      writeBlock(
        gPlaneModal.format(G.PLANE_YZ), gMotionModal.format(clockwise ? G.CW : G.CCW),
        xOutput.format(x), yOutput.format(y), zOutput.format(z),
        jOutput.format(circularOffset.y), kOutput.format(circularOffset.z), getFeed(feed));
      break;
    default:
      linearize(tolerance);
    }
  }
}

// Fallback command->M-code dispatch table for onCommand: commands without an
// explicit case are looked up here by their string id via the dynamic access
// `mapCommand[getCommandStringId(command)]` (see onCommand). That computed lookup
// is why "Find References" reports no uses - it is load-bearing (e.g. COMMAND_END
// -> M02 ends every program). Do not remove.
var mapCommand = {
  COMMAND_END                     : M.END,
  COMMAND_SPINDLE_CLOCKWISE       : M.SPINDLE_CW,
  COMMAND_SPINDLE_COUNTERCLOCKWISE: M.SPINDLE_CCW,
  COMMAND_ORIENTATE_SPINDLE       : M.ORIENT_SPINDLE
};

// CUSTOM: lock (M10/M20/M26) or unlock (M11/M21/M27) the enabled rotary axes.
// COMMAND_LOCK_MULTI_AXIS and COMMAND_UNLOCK_MULTI_AXIS differ only by these codes.
function clampMultiAxis(lock) {
  if (!machineConfiguration.isMultiAxisConfiguration()) {
    return;
  }
  if (aOutput.isEnabled()) {
    writeBlock(fourthAxisClamp.format(lock ? 10 : 11)); // A-axis
  }
  if (bOutput.isEnabled()) {
    writeBlock(fifthAxisClamp.format(lock ? 20 : 21)); // B-axis
  }
  if (cOutput.isEnabled()) {
    writeBlock(sixthAxisClamp.format(lock ? 26 : 27)); // C-axis
  }
}

function onCommand(command) {
  switch (command) {
  case COMMAND_COOLANT_OFF:
    setCoolant(COOLANT_OFF);
    return;
  case COMMAND_COOLANT_ON:
    setCoolant(tool.coolant);
    return;
  case COMMAND_STOP:
    // CUSTOM: send machine to the secondary reference point before the M00 stop.
    if (getProperty("gotoSecondaryHomeAtStop")) {
      writeBlock(gFormat.format(G.HOME_SECONDARY), "P" + getProperty("secondaryHomePositionNumber"));
    }
    writeBlock(mFormat.format(M.STOP));
    forceSpindleSpeed = true;
    forceCoolant = true;
    return;
  case COMMAND_OPTIONAL_STOP:
    writeBlock(mFormat.format(M.OPTIONAL_STOP));
    forceSpindleSpeed = true;
    forceCoolant = true;
    return;
  case COMMAND_START_SPINDLE:
    forceSpindleSpeed = false;
    // CUSTOM: M300 cycle-time reduction - append M300 so the spindle spins up while the
    // tool rapids to the operation start; onSection re-issues the bare M3/M4 right before
    // the cut to wait for the spindle answer signal. spindleConfirmPending drives that.
    spindleConfirmPending = getProperty("useM300") && tool.type != TOOL_PROBE;
    writeBlock(
      sOutput.format(applyMaxSpindleRPM(spindleSpeed)),
      mFormat.format(tool.clockwise ? M.SPINDLE_CW : M.SPINDLE_CCW),
      conditional(spindleConfirmPending, mFormat.format(M.SPINDLE_NO_WAIT)),
      getSpindleSFMComment(spindleSpeed)
    );
    return;
  case COMMAND_STOP_SPINDLE:
    // CUSTOM: M300 cycle-time reduction - append M300 so the spindle stop overlaps the
    // following retract instead of waiting for the answer signal. No confirming M5 is
    // needed: the next tool change requires spindle orientation, which blocks until the
    // spindle has actually stopped and oriented.
    writeBlock(mFormat.format(M.SPINDLE_STOP), conditional(getProperty("useM300"), mFormat.format(M.SPINDLE_NO_WAIT)));
    if (getProperty("dwellAfterStop") > 0) {
      onDwell(getProperty("dwellAfterStop"));
    }
    return;
  case COMMAND_LOAD_TOOL:
    setSpindleLoadMonitor(false); // disable spindle load monitoring
    writeComment(tool.comment);
    var toolCall = "T" + toolFormat.format(tool.number);
    // Next tool to stage (wraps to the first tool after the last); undefined when preload is off or none.
    var preloadTool = getProperty("preloadTool") ? getNextTool(tool.number != getFirstTool().number) : undefined;
    if (getProperty("safeToolChange") == "g116") {
      // G116 macro performs the safe tool change (and stages the next tool via Q) in a single call.
      var qWord = (preloadTool != undefined) ? ("Q" + toolFormat.format(preloadTool.number)) : "";
      writeToolBlock(gFormat.format(116), toolCall, qWord);
    } else if (getProperty("preloadTool")) {
      // Conditional safe change with preload: skip the M6 when the tool is already in the spindle
      // (VTLCN) or already staged (VTLNN); otherwise stage (M64) and change, then preload the next.
      writeBlock("IF [ VTLCN EQ", toolFormat.format(tool.number), "]", skipNLines(5));
      writeBlock("IF [ VTLNN EQ", toolFormat.format(tool.number), "]", skipNLines(3));
      writeBlock("IF [ VTLNN EQ 0 ]", skipNLines(2));
      writeBlock(mFormat.format(64)); // M64: machine-specific (tool-preload related); meaning unconfirmed, left raw
      writeToolBlock(mFormat.format(M.TOOL_CHANGE), toolCall);
      if (preloadTool) {
        writeBlock("T" + toolFormat.format(preloadTool.number)); // preload next/first tool
      } else {
        writeBlock(formatComment("*"));
      }
    } else {
      // Conditional safe change without preload: skip the M6 when the tool is already current.
      writeBlock("IF [ VTLCN EQ", toolFormat.format(tool.number), "]", skipNLines(2));
      writeToolBlock(mFormat.format(M.TOOL_CHANGE), toolCall);
      writeBlock(formatComment("*"));
    }
    setProperty("showSequenceNumbers", saveShowSequenceNumbers);
    return;
  case COMMAND_LOCK_MULTI_AXIS:
    clampMultiAxis(true);
    return;
  case COMMAND_UNLOCK_MULTI_AXIS:
    clampMultiAxis(false);
    return;
  case COMMAND_BREAK_CONTROL:
    return;
  case COMMAND_TOOL_MEASURE:
    return;
  case COMMAND_PROBE_ON:
    return;
  case COMMAND_PROBE_OFF:
    return;
  }

  var mcode = mapCommand[getCommandStringId(command)];
  if (mcode != undefined) {
    if (mcode == "") {
      return; // ignore
    }
    writeBlock(mFormat.format(mcode));
  } else {
    onUnsupportedCommand(command);
  }
}

function onSectionEnd() {
  if (subprogramsAreSupported()) {
    subprogramEnd();
  }
  if (currentSection.isMultiAxis()) {
    writeBlock(gFeedModeModal.format(G.FEED_PER_MIN));
  }

  // Coolant for the finishing tool is left on here and turned off by the next
  // section's tool-change wrap-up (coolantOffWithThroughSpindlePurge), so the
  // through-spindle air purge can detect that through coolant was running. Turning
  // it off pre-emptively here would clear currentCoolantMode and suppress the M339
  // purge whenever the next tool uses a different coolant.
  if (tcp.isSupportedByOperation) {
    writeBlock(conditional(getProperty("useTPOC"), gFormat.format(G.TPOC_OFF)));
  }
  loadMonitorVal = getProperty("loadMonitorVal");

  if (isProbeOperation()) {
    // CUSTOM: Renishaw O9901 macros handle their own probe spin-off; skip O9833.
    if (!getProperty("useRenishawProbing")) {
      writeBlock(settings.probing.macroCall + 9833); // spin the probe off
    }
    if (probeVariables.probeAngleMethod != "G68") {
      setProbeAngle(); // output probe angle rotations if required
    }
  }
  forceAny();
  rotaryAxisDirectionModal.reset(); // reset rotary axis direction code for the next operation
}

// CUSTOM: through-spindle air purge. When an operation running through-spindle
// coolant ends, blow air down the spindle (M339) to clear coolant out of the tool -
// started right after the coolant is shut off and left running through the Z retract,
// then shut off (M9) once the tool is clear of the part. coolantOffWithThroughSpindlePurge()
// replaces the bare COMMAND_COOLANT_OFF that precedes a retract; it returns true when air
// was started, signalling the caller to call stopThroughSpindleAirPurge() after writeRetract(Z).
// currentCoolantMode is read before the coolant-off so it still reflects the ending operation.
function coolantOffWithThroughSpindlePurge() {
  var purgeAir = currentCoolantMode == COOLANT_THROUGH_TOOL || currentCoolantMode == COOLANT_FLOOD_THROUGH_TOOL;
  onCommand(COMMAND_COOLANT_OFF);
  if (purgeAir) {
    writeBlock(mFormat.format(M.COOLANT_AIR_THROUGH), "(Through Air Purge)"); // M339: blow air down the spindle to clear through-tool coolant
  }
  return purgeAir;
}

function stopThroughSpindleAirPurge() {
  writeBlock(mFormat.format(M.COOLANT_OFF)); // M9: stop the through-spindle air now that the tool is clear of the part
}

// CUSTOM: run fn() with block-skip ("/") enabled when the given "blockSkip"-group
// property is on, so the blocks fn() writes are prefixed with a slash and can be
// toggled at the control. Restores the previous skipBlocks state afterwards.
// See the "Block Skip (Optional Blocks)" property group.
function withBlockSkip(propertyName, fn) {
  var saveSkipBlocks = skipBlocks;
  if (getProperty(propertyName)) {
    skipBlocks = true;
  }
  try {
    fn();
  } finally {
    skipBlocks = saveSkipBlocks;
  }
}

// CUSTOM: tool break check (G118). Emitted for any tool whose definition has the
// "break control" checkbox enabled, after the spindle has stopped (M5) and the tool
// has retracted in Z - i.e. just before its tool change, or at the end of program.
function writeBreakControl(checkTool) {
  if (!checkTool.breakControl) {
    return;
  }
  writeComment("BREAK CONTROL T" + toolFormat.format(checkTool.number));
  withBlockSkip("blockSkipBreakControl", function () {
    writeBlock(gFormat.format(118), "X0", "Y0", "S0", "Z" + xyzFormat.format(toPreciseUnit(getProperty("breakControlZ"), IN))); // G118 tool break check
  });
}

/** Output block to do safe retract and/or move to home position. */
function writeRetract() {
  var retract = getRetractParameters.apply(this, arguments);
  if (retract && retract.words.length > 0) {
    if (typeof cancelWCSRotation == "function" && getSetting("retract.cancelRotationOnRetracting", false)) { // cancel rotation before retracting
      cancelWCSRotation();
    }
    if (typeof disableLengthCompensation == "function" && getSetting("allowCancelTCPBeforeRetracting", false) && state.tcpIsActive) {
      disableLengthCompensation(); // cancel TCP before retracting
    }
    for (var i in retract.words) {
      var words = retract.singleLine ? retract.words : retract.words[i];
      switch (retract.method) {
      case "G16":
        gMotionModal.reset();
        if (retract.retractAxes[2]) { // substitute Z-position with Z=VPSLZ when G16 retract method is used
          words = "Z=VPSLZ";
        }
        writeBlock(gFormat.format(16), hFormat.format(0), gMotionModal.format(G.RAPID), words); // G16: machine home/limit retract (safePositionMethod "G16"); left raw, meaning unconfirmed
        break;
      case "G0":
        gMotionModal.reset();
        writeBlock(gAbsIncModal.format(G.ABSOLUTE), gMotionModal.format(G.RAPID), words);
        break;
      default:
        error(subst(localize("Unsupported safe position method '%1'"), retract.method));
      }
      var posX = retract.positions.x == softLimitPositions.x ? MAX : retract.positions.x;
      var posY = retract.positions.y == softLimitPositions.y ? MAX : retract.positions.y;
      var posZ = retract.positions.z == softLimitPositions.z ? MAX : retract.positions.z;
      machineSimulation({
        x          : retract.singleLine || words.indexOf("X") != -1 ? posX : undefined,
        y          : retract.singleLine || words.indexOf("Y") != -1 ? posY : undefined,
        z          : retract.singleLine || words.indexOf("Z") != -1 ? posZ : undefined,
        coordinates: MACHINE
      });
      if (retract.singleLine) {
        break;
      }
    }
  }
}

// CUSTOM: end-of-pallet cleanup that must precede every M60 pallet swap - stop
// cutting, retract Z, home XY, reset the B axis, and optionally G30 to secondary
// home so the table is clear for the shuttle. Runs once for No-Pallets/Single and
// once per pallet copy for Continuous (where it is captured into the body buffer).
function writePerPalletEnd() {
  var purgeThroughSpindleAir = coolantOffWithThroughSpindlePurge();
  onCommand(COMMAND_STOP_SPINDLE);

  if (machineConfiguration.isMultiAxisConfiguration()) {
    cancelWorkPlane();
  }
  writeRetract(Z);
  if (purgeThroughSpindleAir) {
    stopThroughSpindleAirPurge(); // stop through-spindle air now that the tool is clear of the part
  }
  writeBreakControl(tool); // break-check the final tool at program end
  if (getSetting("retract.homeXY.onProgramEnd", false)) {
    writeRetract(settings.retract.homeXY.onProgramEnd);
  }
  // CUSTOM: blank line before final B-axis home positioning (program-end cleanup).
  // writeRetract(Z) above has already set state.retractedZ = true, so the internal
  // writeRetract(Z) inside setWorkPlane is a no-op and only positionABC fires.
  if (machineConfiguration.isMultiAxisConfiguration()) {
    writeln("");
    setWorkPlane(new Vector(0, 0, 0)); // reset working plane
  }

  // CUSTOM: optional G30 P<n> return to secondary reference point at program end.
  if (getProperty("gotoSecondaryHomeAtEnd")) {
    writeBlock(gFormat.format(G.HOME_SECONDARY), "P" + getProperty("secondaryHomePositionNumber"));
  }
}

// CUSTOM: one-time program tail - disable monitoring, chip conveyor off, manual NC,
// program end (M02/RTS) and subprograms. Runs once even in Continuous mode (after
// the loop GOTO; the M02 is effectively unreachable but kept for a clean stop).
function writeProgramTail() {
  setSpindleLoadMonitor(false); // disable spindle load monitoring
  if (getProperty("toolLifeMonitor")) {
    writeBlock("TLFOFF"); // disable tool life monitoring
  }
  if (typeof inspectionProcessSectionEnd == "function") {
    inspectionProcessSectionEnd();
  }
  if (getProperty("useChipConveyor")) {
    writeBlock(mFormat.format(M.CHIP_CONVEYOR_OFF));
  }
  // Process Manual NC commands
  executeManualNC();
  // CUSTOM: when emitting as a subroutine, close with RTS instead of M02 so the
  // file can be CALLed from a separate main program without ending execution.
  if (getProperty("outputAsSubroutine")) {
    writeBlock("RTS");
  } else {
    onCommand(COMMAND_END);
  }

  if (subprogramsAreSupported()) {
    writeSubprograms();
  }
  writeToolCheckEnd();
}

function onClose() {
  optionalSection = false;
  if (isDPRNTopen) {
    inspectionFileOpen();
    inspectionPrintLine("END");
    inspectionFileClose();
    isDPRNTopen = false;
  }
  if (probeVariables.probeAngleMethod == "G68") {
    cancelWorkPlane();
  }

  // CUSTOM: pallet changing (APC) program end.
  var palletMode = getProperty("palletMode");
  if (palletMode == "continuous") {
    // The end-of-pallet cleanup is still redirected, so it becomes the tail of the
    // captured body. Close the capture, then replay the body once per pallet with
    // the part work offsets incremented by the unique-WCS count, an M60 swap after
    // each copy, and a GOTO back to the loop label to run forever.
    writePerPalletEnd();
    palletCapturing = false;
    palletBodyFlush(); // flush the final body segment and release the redirection
    var body = palletBodyBuffer;
    palletBodyBuffer = null;
    var increment = getPalletWcsIncrement();
    for (var p = 0; p < 2; ++p) {
      if (p > 0) {
        writeln("");
      }
      writeComment("PALLET COPY " + (p + 1) + " OF 2");
      write(substitutePalletWcs(body, p * increment));
      writeBlock(mFormat.format(M.PALLET_CHANGE), "(PALLET CHANGE)"); // swap to the next pallet
    }
    // After the second M60 the starting pallet is back in the machine, so jump to
    // the label planted right after the start-pallet check in onOpen.
    writeBlock("GOTO N" + getProperty("palletLoopLabel"));
    writeProgramTail();
  } else {
    writePerPalletEnd();
    if (palletMode == "single") {
      // Shuffle the finished pallet out of the machine for unload.
      writeBlock(mFormat.format(M.PALLET_CHANGE), "(PALLET CHANGE)");
    }
    writeProgramTail();
    // CUSTOM: "Output as subroutine" - the whole toolpath subprogram (RTS and any
    // appended subprograms/tool-check) has been captured into subBodyBuffer; write
    // it out to the O<sub>.<ext> companion file. Fusion's primary output keeps only
    // the small main program written in onOpen.
    if (getProperty("outputAsSubroutine")) {
      writeSubroutineCompanionFile();
    }
  }
}

function inspectionPrintLine() {
  var prefix = "'";
  var suffix = "'";

  for (i in arguments) {
    if (String(arguments[i]).charAt(0) == "@") {
      writeln("PUT " + arguments[i].substring(1));
    } else if (arguments[i].length > 12) {
      var split = arguments[i].match(/.{1,12}/g);
      for (j in split) {
        writeln("PUT " + prefix + split[j] + suffix);
      }
    } else {
      writeln("PUT " + prefix + arguments[i] + suffix);
    }
  }
  writeln("WRITE C");
}

var isResultsFileOpen = false;
function inspectionFileOpen() {
  var reniResFile = "REN-RESULTS"; //File name is hardcoded for renishaw output results
  if (!isResultsFileOpen) {
    writeComment("PROBING FILE OPEN");
    // writeComment(subst("IF ALARM PLEASE DELETE THE %1.TXT AND RESTART THE PROGRAM", reniResFile)); //okuma
    writeln("FWRITC MD1:" + reniResFile + ".TXT;A");
    isResultsFileOpen = true;
  }
}

function inspectionFileClose() {
  if (isResultsFileOpen) {
    writeln("CLOSE C");
    isResultsFileOpen = false;
  }
}

var isDPRNTopen = false;
var WARNING_OUTDATED = 0;
var toolpathIdFormat = createFormat({decimals:5, type:FORMAT_REAL});
var patternInstances = new Array();
var initializePatternInstances = true; // initialize patternInstances array the first time inspectionGetToolpathId is called
function inspectionGetToolpathId(section) {
  if (initializePatternInstances) {
    for (var i = 0; i < getNumberOfSections(); ++i) {
      var _section = getSection(i);
      if (_section.getInternalPatternId) {
        var sectionId = _section.getId();
        var patternId = _section.getInternalPatternId();
        var isPatterned = _section.isPatterned && _section.isPatterned();
        var isMirrored = patternId != _section.getPatternId();
        if (isPatterned || isMirrored) {
          var isKnownPatternId = false;
          for (var j = 0; j < patternInstances.length; j++) {
            if (patternId == patternInstances[j].patternId) {
              patternInstances[j].patternIndex++;
              patternInstances[j].sections.push(sectionId);
              isKnownPatternId = true;
              break;
            }
          }
          if (!isKnownPatternId) {
            patternInstances.push({patternId:patternId, patternIndex:1, sections:[sectionId]});
          }
        }
      }
    }
    initializePatternInstances = false;
  }

  var _operationId = section.getParameter("autodeskcam:operation-id", "");
  var key = -1;
  for (k in patternInstances) {
    if (patternInstances[k].patternId == _operationId) {
      key = k;
      break;
    }
  }
  var _patternId = (key > -1) ? patternInstances[key].sections.indexOf(section.getId()) + 1 : 0;
  var _cycleId = cycle && ("cycleID" in cycle) ? cycle.cycleID : section.getParameter("cycleID", 0);
  if (isProbeOperation(section) && _cycleId == 0 && getGlobalParameter("product-id").toLowerCase().indexOf("fusion") > -1) {
    // we expect the cycleID to be non zero always for macro probing toolpaths, Fusion only
    warningOnce(localize("Outdated macro probing operations detected. Please regenerate all macro probing operations."), WARNING_OUTDATED);
  }
  if (_patternId > 99) {
    error(subst(localize("The maximum number of pattern instances is limited to 99" + EOL +
      "You need to split operation '%1' into separate pattern groups."
    ), section.getParameter("operation-comment", "")));
  }
  if (_cycleId > 99) {
    error(subst(localize("The maximum number of probing cycles is limited to 99" + EOL +
      "You need to split operation '%1' to multiple operations with less than 100 cycles in each operation."
    ), section.getParameter("operation-comment", "")));
  }
  return toolpathIdFormat.format(_operationId + (_cycleId * 0.01) + (_patternId * 0.0001) + 0.00001);
}

function inspectionCreateResultsFileHeader() {
  if (isDPRNTopen) {
    if (!getProperty("singleResultsFile")) {
      inspectionPrintLine("END");
      inspectionFileClose();
      isDPRNTopen = false;
    }
  }

  if (isProbeOperation() && !printProbeResults()) {
    return; // if print results is not desired by probe/ probeWCS
  }

  if (!isDPRNTopen) {
    // check for existence of none alphanumeric characters but not spaces
    var resFile;
    if (getProperty("singleResultsFile")) {
      resFile = getParameter("job-description") + "-RESULTS";
    } else {
      resFile = getParameter("operation-comment") + "-RESULTS";
    }
    resFile = resFile.replace(/:/g, "-");
    resFile = resFile.replace(/[^a-zA-Z0-9 -]/g, "");
    resFile = resFile.replace(/\s/g, "-");
    resFile = resFile.toUpperCase();

    inspectionFileOpen();
    inspectionPrintLine("START");
    inspectionPrintLine("RESULTSFILE ", resFile);

    if (hasGlobalParameter("document-id")) {
      inspectionPrintLine("DOCUMENTID " + getGlobalParameter("document-id").toUpperCase());
    }
    if (hasGlobalParameter("model-version")) {
      inspectionPrintLine("MODELVERSION " + getGlobalParameter("model-version").toUpperCase());
    }
  }
  if (isProbeOperation() && printProbeResults()) {
    isDPRNTopen = true;
  }
}

function getPointNumber() {
  if (typeof inspectionWriteVariables == "function") {
    return (inspectionVariables.pointNumber);
  } else {
    return ("@VS62");
  }
}

function inspectionWriteCADTransform() {
  var cadOrigin = currentSection.getModelOrigin();
  var cadWorkPlane = currentSection.getModelPlane().getTransposed();
  var cadEuler = cadWorkPlane.getEuler2(EULER_XYZ_S);
  inspectionPrintLine(
    "G331 N",
    getPointNumber(),
    " A" + abcFormat.format(cadEuler.x),
    " B" + abcFormat.format(cadEuler.y),
    " C" + abcFormat.format(cadEuler.z),
    " X" + xyzFormat.format(-cadOrigin.x),
    " Y" + xyzFormat.format(-cadOrigin.y),
    " Z" + xyzFormat.format(-cadOrigin.z)
  );
}

function inspectionWriteWorkplaneTransform() {
  var orientation = (machineConfiguration.isMultiAxisConfiguration() && getCurrentDirection() != undefined) ? machineConfiguration.getOrientation(getCurrentDirection()) : currentSection.workPlane;
  var abc = orientation.getEuler2(EULER_XYZ_S);
  inspectionPrintLine(
    "G330 N",
    getPointNumber(),
    " A" + abcFormat.format(abc.x),
    " B" + abcFormat.format(abc.y),
    " C" + abcFormat.format(abc.z),
    " X" + xyzFormat.format(0),
    " Y" + xyzFormat.format(0),
    " Z" + xyzFormat.format(0),
    " I0 R0"
  );
}

function writeProbingToolpathInformation(cycleDepth) {
  inspectionPrintLine("TOOLPATHID " + inspectionGetToolpathId(currentSection));
  if (isInspectionOperation()) {
    inspectionPrintLine("TOOLPATH " + getParameter("operation-comment").toUpperCase().replace(/[()]/g, ""));
  } else {
    inspectionPrintLine("CYCLEDEPTH " + xyzFormat.format(cycleDepth));
  }
}

// >>>>> INCLUDED FROM include_files/commonFunctions.cpi
// internal variables, do not change
var receivedMachineConfiguration;
var tcp = {isSupportedByControl:getSetting("supportsTCP", true), isSupportedByMachine:false, isSupportedByOperation:false};
var state = {
  retractedX              : false, // specifies that the machine has been retracted in X
  retractedY              : false, // specifies that the machine has been retracted in Y
  retractedZ              : false, // specifies that the machine has been retracted in Z
  tcpIsActive             : false, // specifies that TCP is currently active
  twpIsActive             : false, // specifies that TWP is currently active
  lengthCompensationActive: !getSetting("outputToolLengthCompensation", true), // specifies that tool length compensation is active
  mainState               : true // specifies the current context of the state (true = main, false = optional)
};
var validateLengthCompensation = getSetting("outputToolLengthCompensation", true); // disable validation when outputToolLengthCompensation is disabled
var multiAxisFeedrate;
var sequenceNumber;
var optionalSection = false;
var currentWorkOffset;
var forceSpindleSpeed = false;
var spindleConfirmPending = false; // CUSTOM: M300 - a spindle-start with M300 was issued, so re-confirm the spindle (M3/M4) before cutting
var operationNeedsSafeStart = false; // used to convert blocks to optional for safeStartAllOperations

function activateMachine() {
  // disable unsupported rotary axes output
  if (!machineConfiguration.isMachineCoordinate(0) && (typeof aOutput != "undefined")) {
    aOutput.disable();
  }
  if (!machineConfiguration.isMachineCoordinate(1) && (typeof bOutput != "undefined")) {
    bOutput.disable();
  }
  if (!machineConfiguration.isMachineCoordinate(2) && (typeof cOutput != "undefined")) {
    cOutput.disable();
  }

  // setup usage of useTiltedWorkplane
  settings.workPlaneMethod.useTiltedWorkplane = getProperty("useTiltedWorkplane") != undefined ? getProperty("useTiltedWorkplane") :
    getSetting("workPlaneMethod.useTiltedWorkplane", false);
  settings.workPlaneMethod.useABCPrepositioning = getSetting("workPlaneMethod.useABCPrepositioning", true);

  if (!machineConfiguration.isMultiAxisConfiguration()) {
    return; // don't need to modify any settings for 3-axis machines
  }

  // identify if any of the rotary axes has TCP enabled
  var axes = [machineConfiguration.getAxisU(), machineConfiguration.getAxisV(), machineConfiguration.getAxisW()];
  tcp.isSupportedByMachine = axes.some(function(axis) {return axis.isEnabled() && axis.isTCPEnabled();}); // true if TCP is enabled on any rotary axis
  if (tcp.isSupportedByMachine) {
    bufferRotaryMoves = false; // disable bufferRotaryMoves if TCP is enabled on any rotary axis
  }

  // save multi-axis feedrate settings from machine configuration
  var mode = machineConfiguration.getMultiAxisFeedrateMode();
  var type = mode == FEED_INVERSE_TIME ? machineConfiguration.getMultiAxisFeedrateInverseTimeUnits() :
    (mode == FEED_DPM ? machineConfiguration.getMultiAxisFeedrateDPMType() : DPM_STANDARD);
  multiAxisFeedrate = {
    mode     : mode,
    maximum  : machineConfiguration.getMultiAxisFeedrateMaximum(),
    type     : type,
    tolerance: mode == FEED_DPM ? machineConfiguration.getMultiAxisFeedrateOutputTolerance() : 0,
    bpwRatio : mode == FEED_DPM ? machineConfiguration.getMultiAxisFeedrateBpwRatio() : 1
  };

  // setup of retract/reconfigure  TAG: Only needed until post kernel supports these machine config settings
  if (receivedMachineConfiguration && machineConfiguration.performRewinds()) {
    safeRetractDistance = machineConfiguration.getSafeRetractDistance();
    safePlungeFeed = machineConfiguration.getSafePlungeFeedrate();
    safeRetractFeed = machineConfiguration.getSafeRetractFeedrate();
  }
  if (typeof safeRetractDistance == "number" && getProperty("safeRetractDistance") != undefined && getProperty("safeRetractDistance") != 0) {
    safeRetractDistance = getProperty("safeRetractDistance");
  }

  if (revision >= 50294) {
    activateAutoPolarMode({tolerance:tolerance / 2, optimizeType:OPTIMIZE_AXIS, expandCycles:getSetting("polarCycleExpandMode", EXPAND_ALL)});
  }

  if (machineConfiguration.isHeadConfiguration() && getSetting("workPlaneMethod.compensateToolLength", false)) {
    for (var i = 0; i < getNumberOfSections(); ++i) {
      var section = getSection(i);
      if (section.isMultiAxis()) {
        machineConfiguration.setToolLength(getBodyLength(section.getTool())); // define the tool length for head adjustments
        section.optimizeMachineAnglesByMachine(machineConfiguration, OPTIMIZE_AXIS);
      }
    }
  } else {
    optimizeMachineAngles2(OPTIMIZE_AXIS);
  }
}

function getBodyLength(tool) {
  for (var i = 0; i < getNumberOfSections(); ++i) {
    var section = getSection(i);
    if (tool.number == section.getTool().number) {
      if (section.hasParameter("operation:tool_assemblyGaugeLength")) { // For Fusion
        return section.getParameter("operation:tool_assemblyGaugeLength", tool.bodyLength + tool.holderLength);
      } else { // Legacy products
        return section.getParameter("operation:tool_overallLength", tool.bodyLength + tool.holderLength);
      }
    }
  }
  return tool.bodyLength + tool.holderLength;
}

function getFeed(f) {
  // CUSTOM: feed per rev - when in G95 mode the feedrate arrives in per-rev units; pass through unchanged
  if (sectionFeedMode == FEED_PER_REVOLUTION) {
    return feedOutput.format(f);
  }
  if (typeof activeMovements != "undefined" && activeMovements) {
    var feedContext = activeMovements[movement];
    if (feedContext != undefined) {
      if (!feedFormat.areDifferent(feedContext.feed, f)) {
        if (feedContext.id == currentFeedId) {
          return ""; // nothing has changed
        }
        forceFeed();
        currentFeedId = feedContext.id;
        return settings.parametricFeeds.feedOutputVariable + (settings.parametricFeeds.firstFeedParameter + feedContext.id);
      }
    }
    currentFeedId = undefined; // force parametric feed next time
  }
  return feedOutput.format(f * spindleSpeedScale);
}

function validateCommonParameters() {
  validateToolData();
  for (var i = 0; i < getNumberOfSections(); ++i) {
    var section = getSection(i);
    if (getSection(0).workOffset == 0 && section.workOffset > 0) {
      if (!(typeof wcsDefinitions != "undefined" && wcsDefinitions.useZeroOffset)) {
        error(localize("Using multiple work offsets is not possible if the initial work offset is 0."));
      }
    }
    if (section.isMultiAxis()) {
      if (!section.isOptimizedForMachine() &&
        (!getSetting("workPlaneMethod.useTiltedWorkplane", false) || !getSetting("supportsToolVectorOutput", false))) {
        error(localize("This postprocessor requires a machine configuration for 5-axis simultaneous toolpath."));
      }
      if (machineConfiguration.getMultiAxisFeedrateMode() == FEED_INVERSE_TIME && !getSetting("supportsInverseTimeFeed", true)) {
        error(localize("This postprocessor does not support inverse time feedrates."));
      }
      if (getSetting("supportsToolVectorOutput", false) && !tcp.isSupportedByControl) {
        error(localize("Incompatible postprocessor settings detected." + EOL +
        "Setting 'supportsToolVectorOutput' requires setting 'supportsTCP' to be enabled as well."));
      }
    }
  }
  if (!tcp.isSupportedByControl && tcp.isSupportedByMachine) {
    error(localize("The machine configuration has TCP enabled which is not supported by this postprocessor."));
  }
  if (getProperty("safePositionMethod") == "clearanceHeight") {
    var msg = "-Attention- Property 'Safe Retracts' is set to 'Clearance Height'." + EOL +
      "Ensure the clearance height will clear the part and or fixtures." + EOL +
      "Raise the Z-axis to a safe height before starting the program.";
    warning(msg);
    writeComment(msg);
  }
  // CUSTOM: prominently flag the intentionally unsafe multi-WCS clearance-height
  // mode in both the post log and the NC header when it can affect this program.
  if (getProperty("useClearanceHeightBetweenWCS") && getUniqueWorkOffsets(true).length > 1) {
    if (getProperty("safePositionMethod") == "clearanceHeight") {
      error(localize("'Use clearance height between WCS offsets' requires 'Safe Retracts' to be set to G0 or G16 so tool changes still fully retract."));
    }
    var wcsMsg = "-Attention- 'Use clearance height between WCS offsets' is enabled." + EOL +
      "Every WCS must have the same Z-zero, and every programmed clearance height must clear all parts and fixtures." + EOL +
      "Verify the NC program and machine setup before running.";
    warning(wcsMsg);
    writeComment(wcsMsg);
  }
}

function validateToolData() {
  var _default = 99999;
  var _propMaxRPM = getProperty("maximumSpindleRPM");
  var _maximumSpindleRPM = machineConfiguration.getMaximumSpindleSpeed() > 0 ? machineConfiguration.getMaximumSpindleSpeed() :
    (_propMaxRPM > 0 ? _propMaxRPM : (settings.maximumSpindleRPM == undefined ? _default : settings.maximumSpindleRPM));
  var _maximumToolNumber = machineConfiguration.isReceived() && machineConfiguration.getNumberOfTools() > 0 ? machineConfiguration.getNumberOfTools() :
    settings.maximumToolNumber == undefined ? _default : settings.maximumToolNumber;
  var _maximumToolLengthOffset = settings.maximumToolLengthOffset == undefined ? _default : settings.maximumToolLengthOffset;
  var _maximumToolDiameterOffset = settings.maximumToolDiameterOffset == undefined ? _default : settings.maximumToolDiameterOffset;

  var header = ["Detected maximum values are out of range.", "Maximum values:"];
  var warnings = {
    toolNumber    : {msg:"Tool number value exceeds the maximum value for tool: " + EOL, max:" Tool number: " + _maximumToolNumber, values:[]},
    lengthOffset  : {msg:"Tool length offset value exceeds the maximum value for tool: " + EOL, max:" Tool length offset: " + _maximumToolLengthOffset, values:[]},
    diameterOffset: {msg:"Tool diameter offset value exceeds the maximum value for tool: " + EOL, max:" Tool diameter offset: " + _maximumToolDiameterOffset, values:[]},
    spindleSpeed  : {msg:"Spindle speed exceeds the maximum value for operation: " + EOL, max:" Spindle speed: " + _maximumSpindleRPM, values:[]}
  };

  var toolIds = [];
  for (var i = 0; i < getNumberOfSections(); ++i) {
    var section = getSection(i);
    if (toolIds.indexOf(section.getTool().getToolId()) === -1) { // loops only through sections which have a different tool ID
      var toolNumber = section.getTool().number;
      var lengthOffset = section.getTool().lengthOffset;
      var diameterOffset = section.getTool().diameterOffset;
      var comment = section.getParameter("operation-comment", "");

      if (toolNumber > _maximumToolNumber && !getProperty("toolAsName")) {
        warnings.toolNumber.values.push(SP + toolNumber + EOL);
      }
      if (lengthOffset > _maximumToolLengthOffset) {
        warnings.lengthOffset.values.push(SP + "Tool " + toolNumber + " (" + comment + "," + " Length offset: " + lengthOffset + ")" + EOL);
      }
      if (diameterOffset > _maximumToolDiameterOffset) {
        warnings.diameterOffset.values.push(SP + "Tool " + toolNumber + " (" + comment + "," + " Diameter offset: " + diameterOffset + ")" + EOL);
      }
      toolIds.push(section.getTool().getToolId());
    }
    // loop through all sections regardless of tool id for idenitfying spindle speeds

    // identify if movement ramp is used in current toolpath, use ramp spindle speed for comparisons
    var ramp = section.getMovements() & ((1 << MOVEMENT_RAMP) | (1 << MOVEMENT_RAMP_ZIG_ZAG) | (1 << MOVEMENT_RAMP_PROFILE) | (1 << MOVEMENT_RAMP_HELIX));
    var _sectionSpindleSpeed = Math.max(section.getTool().spindleRPM, ramp ? section.getTool().rampingSpindleRPM : 0, 0);
    if (_sectionSpindleSpeed > _maximumSpindleRPM) {
      warnings.spindleSpeed.values.push(SP + section.getParameter("operation-comment", "") + " (" + _sectionSpindleSpeed + " RPM" + ")" + EOL);
    }
  }

  // sort lists by tool number
  warnings.toolNumber.values.sort(function(a, b) {return a - b;});
  warnings.lengthOffset.values.sort(function(a, b) {return a.localeCompare(b);});
  warnings.diameterOffset.values.sort(function(a, b) {return a.localeCompare(b);});

  var warningMessages = [];
  for (var key in warnings) {
    if (warnings[key].values != "") {
      header.push(warnings[key].max); // add affected max values to the header
      warningMessages.push(warnings[key].msg + warnings[key].values.join(""));
    }
  }
  if (warningMessages.length != 0) {
    warningMessages.unshift(header.join(EOL) + EOL);
    warning(warningMessages.join(EOL));
  }
}

function forceFeed() {
  currentFeedId = undefined;
  feedOutput.reset();
}

/** Force output of X, Y, and Z. */
function forceXYZ() {
  xOutput.reset();
  yOutput.reset();
  zOutput.reset();
}

/** Force output of A, B, and C. */
function forceABC() {
  aOutput.reset();
  bOutput.reset();
  cOutput.reset();
}

/** Force output of X, Y, Z, A, B, C, and F on next output. */
function forceAny() {
  forceXYZ();
  forceABC();
  forceFeed();
}

/**
  Writes the specified block.
*/
function writeBlock() {
  var text = formatWords(arguments);
  if (!text) {
    return;
  }
  var prefix = getSetting("sequenceNumberPrefix", "N");
  var suffix = getSetting("writeBlockSuffix", "");
  if ((optionalSection || skipBlocks) && !getSetting("supportsOptionalBlocks", true)) {
    error(localize("Optional blocks are not supported by this post."));
  }
  if (getProperty("showSequenceNumbers") == "true") {
    if (sequenceNumber == undefined || sequenceNumber >= settings.maximumSequenceNumber) {
      sequenceNumber = getProperty("sequenceNumberStart");
    }
    if (optionalSection || skipBlocks) {
      writeWords2("/", prefix + sequenceNumber, text + suffix);
    } else {
      writeWords2(prefix + sequenceNumber, text + suffix);
    }
    sequenceNumber += getProperty("sequenceNumberIncrement");
  } else {
    if (optionalSection || skipBlocks) {
      writeWords2("/", text + suffix);
    } else {
      writeWords(text + suffix);
    }
  }
}

validate(settings.comments, "Setting 'comments' is required but not defined.");
function formatComment(text) {
  var prefix = settings.comments.prefix;
  var suffix = settings.comments.suffix;
  var _permittedCommentChars = settings.comments.permittedCommentChars == undefined ? "" : settings.comments.permittedCommentChars;
  switch (settings.comments.outputFormat) {
  case "upperCase":
    text = text.toUpperCase();
    _permittedCommentChars = _permittedCommentChars.toUpperCase();
    break;
  case "lowerCase":
    text = text.toLowerCase();
    _permittedCommentChars = _permittedCommentChars.toLowerCase();
    break;
  case "ignoreCase":
    _permittedCommentChars = _permittedCommentChars.toUpperCase() + _permittedCommentChars.toLowerCase();
    break;
  default:
    error(localize("Unsupported option specified for setting 'comments.outputFormat'."));
  }
  if (_permittedCommentChars != "") {
    text = filterText(String(text), _permittedCommentChars);
  }
  text = String(text).substring(0, settings.comments.maximumLineLength - prefix.length - suffix.length);
  return text != "" ? prefix + text + suffix : "";
}

/**
  Output a comment.
*/
function writeComment(text) {
  if (!text) {
    return;
  }
  // CUSTOM: also treat the literal two-character sequence \n as a line break, so
  // multi-line comments authored in Fusion's single-line Manual NC "Comment"
  // field (which has no way to enter a real newline) can still wrap onto
  // multiple (...) lines in the output.
  var comments = String(text).replace(/\\n/g, "\n").split(/\r?\n/);
  for (comment in comments) {
    var _comment = formatComment(comments[comment]);
    if (_comment) {
      if (getSetting("comments.showSequenceNumbers", false)) {
        writeBlock(_comment);
      } else {
        writeln(_comment);
      }
    }
  }
}

function onComment(text) {
  writeComment(text);
}

/**
  Writes the specified block - used for tool changes only.
*/
function writeToolBlock() {
  var show = getProperty("showSequenceNumbers");
  setProperty("showSequenceNumbers", (show == "true" || show == "toolChange") ? "true" : "false");
  writeBlock(arguments);
  setProperty("showSequenceNumbers", show);
  machineSimulation({/*x:toPreciseUnit(200, MM), y:toPreciseUnit(200, MM), coordinates:MACHINE,*/ mode:TOOLCHANGE}); // move machineSimulation to a tool change position
}

var skipBlocks = false;
var initialState = JSON.parse(JSON.stringify(state)); // save initial state
var optionalState = JSON.parse(JSON.stringify(state));
var saveCurrentSectionId = undefined;
function writeStartBlocks(isRequired, code) {
  var saveSkipBlocks = skipBlocks;
  var saveMainState = state; // save main state

  if (!isRequired) {
    if (!getProperty("safeStartAllOperations", false)) {
      return; // when safeStartAllOperations is disabled, dont output code and return
    }
    if (saveCurrentSectionId != getCurrentSectionId()) {
      saveCurrentSectionId = getCurrentSectionId();
      forceModals(); // force all modal variables when entering a new section
      optionalState = Object.create(initialState); // reset optionalState to initialState when entering a new section
    }
    skipBlocks = true; // if values are not required, but safeStartAllOperations is enabled - write following blocks as optional
    state = optionalState; // set state to optionalState if skipBlocks is true
    state.mainState = false;
  }
  code(); // writes out the code which is passed to this function as an argument

  state = saveMainState; // restore main state
  skipBlocks = saveSkipBlocks; // restore skipBlocks value
}

var pendingRadiusCompensation = -1;
function onRadiusCompensation() {
  pendingRadiusCompensation = radiusCompensation;
  if (pendingRadiusCompensation >= 0 && !getSetting("supportsRadiusCompensation", true)) {
    error(localize("Radius compensation mode is not supported."));
    return;
  }
}

function onPassThrough(text) {
  var commands = String(text).split(",");
  for (text in commands) {
    writeBlock(commands[text]);
  }
}

function forceModals() {
  if (arguments.length == 0) { // reset all modal variables listed below
    var modals = [
      "gMotionModal",
      "gPlaneModal",
      "gAbsIncModal",
      "gFeedModeModal",
      "feedOutput"
    ];
    if (operationNeedsSafeStart && (typeof currentSection != "undefined" && currentSection.isMultiAxis())) {
      modals.push("fourthAxisClamp", "fifthAxisClamp", "sixthAxisClamp");
    }
    for (var i = 0; i < modals.length; ++i) {
      if (typeof this[modals[i]] != "undefined") {
        this[modals[i]].reset();
      }
    }
  } else {
    for (var i in arguments) {
      arguments[i].reset(); // only reset the modal variable passed to this function
    }
  }
}

/** Helper function to be able to use a default value for settings which do not exist. */
function getSetting(setting, defaultValue) {
  var result = defaultValue;
  var keys = setting.split(".");
  var obj = settings;
  for (var i in keys) {
    if (obj[keys[i]] != undefined) { // setting does exist
      result = obj[keys[i]];
      if (typeof [keys[i]] === "object") {
        obj = obj[keys[i]];
        continue;
      }
    } else { // setting does not exist, use default value
      if (defaultValue != undefined) {
        result = defaultValue;
      } else {
        error("Setting '" + keys[i] + "' has no default value and/or does not exist.");
        return undefined;
      }
    }
  }
  return result;
}

function getForwardDirection(_section) {
  var forward = undefined;
  var _optimizeType = settings.workPlaneMethod && settings.workPlaneMethod.optimizeType;
  if (_section.isMultiAxis()) {
    forward = _section.workPlane.forward;
  } else if (!getSetting("workPlaneMethod.useTiltedWorkplane", false) && machineConfiguration.isMultiAxisConfiguration()) {
    if (_optimizeType == undefined) {
      var saveRotation = getRotation();
      getWorkPlaneMachineABC(_section, true);
      forward = getRotation().forward;
      setRotation(saveRotation); // reset rotation
    } else {
      var abc = getWorkPlaneMachineABC(_section, false);
      var forceAdjustment = settings.workPlaneMethod.optimizeType == OPTIMIZE_TABLES || settings.workPlaneMethod.optimizeType == OPTIMIZE_BOTH;
      forward = machineConfiguration.getOptimizedDirection(_section.workPlane.forward, abc, false, forceAdjustment);
    }
  } else {
    forward = getRotation().forward;
  }
  return forward;
}

function getRetractParameters() {
  var _arguments = typeof arguments[0] === "object" ? arguments[0].axes : arguments;
  var singleLine = arguments[0].singleLine == undefined ? true : arguments[0].singleLine;
  var words = []; // store all retracted axes in an array
  var retractAxes = new Array(false, false, false);
  var method = getProperty("safePositionMethod", "undefined");
  if (method == "clearanceHeight") {
    if (!is3D()) {
      error(localize("Safe retract option 'Clearance Height' is only supported when all operations are along the setup Z-axis."));
    }
    return undefined;
  }
  validate(settings.retract, "Setting 'retract' is required but not defined.");
  validate(_arguments.length != 0, "No axis specified for getRetractParameters().");
  for (i in _arguments) {
    retractAxes[_arguments[i]] = true;
  }
  if ((retractAxes[0] || retractAxes[1]) && !state.retractedZ) { // retract Z first before moving to X/Y home
    error(localize("Retracting in X/Y is not possible without being retracted in Z."));
    return undefined;
  }
  // special conditions
  if (retractAxes[0] || retractAxes[1]) {
    method = getSetting("retract.methodXY", method);
  }
  if (retractAxes[2]) {
    method = getSetting("retract.methodZ", method);
  }
  // define home positions
  var useZeroValues = (settings.retract.useZeroValues && settings.retract.useZeroValues.indexOf(method) != -1);
  var _xHome = machineConfiguration.hasHomePositionX() && !useZeroValues ? machineConfiguration.getHomePositionX() : toPreciseUnit(0, MM);
  var _yHome = machineConfiguration.hasHomePositionY() && !useZeroValues ? machineConfiguration.getHomePositionY() : toPreciseUnit(0, MM);
  var _zHome = machineConfiguration.getRetractPlane() != 0 && !useZeroValues ? machineConfiguration.getRetractPlane() : toPreciseUnit(0, MM);
  for (var i = 0; i < _arguments.length; ++i) {
    switch (_arguments[i]) {
    case X:
      if (!state.retractedX) {
        words.push("X" + xyzFormat.format(_xHome));
        xOutput.reset();
        state.retractedX = true;
      }
      break;
    case Y:
      if (!state.retractedY) {
        words.push("Y" + xyzFormat.format(_yHome));
        yOutput.reset();
        state.retractedY = true;
      }
      break;
    case Z:
      if (!state.retractedZ) {
        words.push("Z" + xyzFormat.format(_zHome));
        zOutput.reset();
        state.retractedZ = true;
      }
      break;
    default:
      error(localize("Unsupported axis specified for getRetractParameters()."));
      return undefined;
    }
  }
  return {
    method     : method,
    retractAxes: retractAxes,
    words      : words,
    positions  : {
      x: retractAxes[0] ? _xHome : undefined,
      y: retractAxes[1] ? _yHome : undefined,
      z: retractAxes[2] ? _zHome : undefined},
    singleLine: singleLine};
}

/** Returns true when subprogram logic does exist into the post. */
function subprogramsAreSupported() {
  return typeof subprogramState != "undefined";
}

// Start of machine simulation connection move support
var debugSimulation = false; // enable to output debug information for connection move support in the NC program
var TCPON = "TCP ON";
var TCPOFF = "TCP OFF";
var TWPON = "TWP ON";
var TWPOFF = "TWP OFF";
var TOOLCHANGE = "TOOL CHANGE";
var RETRACTTOOLAXIS = "RETRACT TOOLAXIS";
var WORK = "WORK CS";
var MACHINE = "MACHINE CS";
var MIN = "MIN";
var MAX = "MAX";
var WARNING_NON_RANGE = [0, 1, 2];
var isTwpOn;
var isTcpOn;
/**
 * Helper function for connection moves in machine simulation.
 * @param {Object} parameters An object containing the desired options for machine simulation.
 * @note Available properties are:
 * @param {Number} x X axis position, alternatively use MIN or MAX to move to the axis limit
 * @param {Number} y Y axis position, alternatively use MIN or MAX to move to the axis limit
 * @param {Number} z Z axis position, alternatively use MIN or MAX to move to the axis limit
 * @param {Number} a A axis position (in radians)
 * @param {Number} b B axis position (in radians)
 * @param {Number} c C axis position (in radians)
 * @param {Number} feed desired feedrate, automatically set to high/current feedrate if not specified
 * @param {String} mode mode TCPON | TCPOFF | TWPON | TWPOFF | TOOLCHANGE | RETRACTTOOLAXIS
 * @param {String} coordinates WORK | MACHINE - if undefined, work coordinates will be used by default
 * @param {Number} eulerAngles the calculated Euler angles for the workplane
 * @example
  machineSimulation({a:abc.x, b:abc.y, c:abc.z, coordinates:MACHINE});
  machineSimulation({x:toPreciseUnit(200, MM), y:toPreciseUnit(200, MM), coordinates:MACHINE, mode:TOOLCHANGE});
*/
function machineSimulation(parameters) {
  if (revision < 50198 || skipBlocks || (getSimulationStreamPath() == "" && !debugSimulation)) {
    return; // return when post kernel revision is lower than 50198 or when skipBlocks is enabled
  }
  getAxisLimit = function(axis, limit) {
    validate(limit == MIN || limit == MAX, subst(localize("Invalid argument \"%1\" passed to the machineSimulation function."), limit));
    var range = axis.getRange();
    if (range.isNonRange()) {
      var axisLetters = ["X", "Y", "Z"];
      var warningMessage = subst(localize("An attempt was made to move the \"%1\" axis to its MIN/MAX limits during machine simulation, but its range is set to \"unlimited\"." + EOL +
        "A limited range must be set for the \"%1\" axis in the machine definition, or these motions will not be shown in machine simulation."), axisLetters[axis.getCoordinate()]);
      warningOnce(warningMessage, WARNING_NON_RANGE[axis.getCoordinate()]);
      return undefined;
    }
    return limit == MIN ? range.minimum : range.maximum;
  };
  var x = (isNaN(parameters.x) && parameters.x) ? getAxisLimit(machineConfiguration.getAxisX(), parameters.x) : parameters.x;
  var y = (isNaN(parameters.y) && parameters.y) ? getAxisLimit(machineConfiguration.getAxisY(), parameters.y) : parameters.y;
  var z = (isNaN(parameters.z) && parameters.z) ? getAxisLimit(machineConfiguration.getAxisZ(), parameters.z) : parameters.z;
  var rotaryAxesErrorMessage = localize("Invalid argument for rotary axes passed to the machineSimulation function. Only numerical values are supported.");
  var a = (isNaN(parameters.a) && parameters.a) ? error(rotaryAxesErrorMessage) : parameters.a;
  var b = (isNaN(parameters.b) && parameters.b) ? error(rotaryAxesErrorMessage) : parameters.b;
  var c = (isNaN(parameters.c) && parameters.c) ? error(rotaryAxesErrorMessage) : parameters.c;
  var coordinates = parameters.coordinates;
  var eulerAngles = parameters.eulerAngles;
  var feed = parameters.feed;
  if (feed === undefined && typeof gMotionModal !== "undefined") {
    feed = gMotionModal.getCurrent() !== 0;
  }
  var mode = parameters.mode;
  var performToolChange = mode == TOOLCHANGE;
  if (mode !== undefined && ![TCPON, TCPOFF, TWPON, TWPOFF, TOOLCHANGE, RETRACTTOOLAXIS].includes(mode)) {
    error(subst("Mode '%1' is not supported.", mode));
  }

  // mode takes precedence over TCP/TWP states
  var enableTCP = isTcpOn;
  var enableTWP = isTwpOn;
  if (mode === TCPON || mode === TCPOFF) {
    enableTCP = mode === TCPON;
  } else if (mode === TWPON || mode === TWPOFF) {
    enableTWP = mode === TWPON;
  } else {
    enableTCP = typeof state !== "undefined" && state.tcpIsActive;
    enableTWP = typeof state !== "undefined" && state.twpIsActive;
  }
  var disableTCP = !enableTCP;
  var disableTWP = !enableTWP;
  if (disableTWP) {
    simulation.setTWPModeOff();
    isTwpOn = false;
  }
  if (disableTCP) {
    simulation.setTCPModeOff();
    isTcpOn = false;
  }
  if (enableTCP) {
    simulation.setTCPModeOn();
    isTcpOn = true;
  }
  if (enableTWP) {
    if (settings.workPlaneMethod.eulerConvention == undefined) {
      simulation.setTWPModeAlignToCurrentPose();
    } else if (eulerAngles) {
      simulation.setTWPModeByEulerAngles(settings.workPlaneMethod.eulerConvention, eulerAngles.x, eulerAngles.y, eulerAngles.z);
    }
    isTwpOn = true;
  }
  if (mode == RETRACTTOOLAXIS) {
    simulation.retractAlongToolAxisToLimit();
  }

  if (debugSimulation) {
    writeln("  DEBUG" + JSON.stringify(parameters));
    writeln("  DEBUG" + JSON.stringify({isTwpOn:isTwpOn, isTcpOn:isTcpOn, feed:feed}));
  }

  if (x !== undefined || y !== undefined || z !== undefined || a !== undefined || b !== undefined || c !== undefined) {
    if (x !== undefined) {simulation.setTargetX(x);}
    if (y !== undefined) {simulation.setTargetY(y);}
    if (z !== undefined) {simulation.setTargetZ(z);}
    if (a !== undefined) {simulation.setTargetA(a);}
    if (b !== undefined) {simulation.setTargetB(b);}
    if (c !== undefined) {simulation.setTargetC(c);}

    if (feed != undefined && feed) {
      simulation.setMotionToLinear();
      simulation.setFeedrate(typeof feed == "number" ? feed : feedOutput.getCurrent() == 0 ? highFeedrate : feedOutput.getCurrent());
    } else {
      simulation.setMotionToRapid();
    }

    if (coordinates != undefined && coordinates == MACHINE) {
      simulation.moveToTargetInMachineCoords();
    } else {
      simulation.moveToTargetInWorkCoords();
    }
  }
  if (performToolChange) {
    simulation.performToolChangeCycle();
    simulation.moveToTargetInMachineCoords();
  }
}
// <<<<< INCLUDED FROM include_files/commonFunctions.cpi
// >>>>> INCLUDED FROM include_files/defineWorkPlane.cpi
validate(settings.workPlaneMethod, "Setting 'workPlaneMethod' is required but not defined.");
function defineWorkPlane(_section, _setWorkPlane) {
  var abc = new Vector(0, 0, 0);
  if (settings.workPlaneMethod.forceMultiAxisIndexing || !is3D() || machineConfiguration.isMultiAxisConfiguration()) {
    if (isPolarModeActive()) {
      abc = getCurrentDirection();
    } else if (_section.isMultiAxis()) {
      forceWorkPlane();
      cancelTransformation();
      abc = _section.isOptimizedForMachine() ? _section.getInitialToolAxisABC() : _section.getGlobalInitialToolAxis();
    } else if (settings.workPlaneMethod.useTiltedWorkplane && settings.workPlaneMethod.eulerConvention != undefined) {
      if (settings.workPlaneMethod.eulerCalculationMethod == "machine" && machineConfiguration.isMultiAxisConfiguration()) {
        abc = machineConfiguration.getOrientation(getWorkPlaneMachineABC(_section, true)).getEuler2(settings.workPlaneMethod.eulerConvention);
      } else {
        abc = _section.workPlane.getEuler2(settings.workPlaneMethod.eulerConvention);
      }
    } else {
      abc = getWorkPlaneMachineABC(_section, true);
    }

    // CUSTOM: tombstone rotary WCS offset - shift the rotary table axis by the
    // section's WCS rank * spacing BEFORE the abc is dispatched to setWorkPlane /
    // positionABC / writeFixtureOffset, so every downstream sink (including the
    // diff check in onSection that calls defineWorkPlane(prev/curr, false)) sees
    // the offset uniformly.
    abc = applyTombstoneRotaryOffset(_section, abc);

    if (_setWorkPlane) {
      if (_section.isMultiAxis() || isPolarModeActive()) { // 4-5x simultaneous operations
        cancelWorkPlane();
        if (_section.isOptimizedForMachine()) {
          positionABC(abc, true);
        } else {
          setCurrentDirection(abc);
        }
      } else { // 3x and/or 3+2x operations
        setWorkPlane(abc);
      }
    }
  } else {
    var remaining = _section.workPlane;
    if (!isSameDirection(remaining.forward, new Vector(0, 0, 1))) {
      error(localize("Tool orientation is not supported."));
      return abc;
    }
    setRotation(remaining);
  }
  tcp.isSupportedByOperation = isTCPSupportedByOperation(_section);
  return abc;
}

function isTCPSupportedByOperation(_section) {
  var _tcp = _section.getOptimizedTCPMode() == OPTIMIZE_NONE;
  if (!_section.isMultiAxis() && (settings.workPlaneMethod.useTiltedWorkplane ||
    (machineConfiguration.isMultiAxisConfiguration() && settings.workPlaneMethod.optimizeType != undefined ?
      getWorkPlaneMachineABC(_section, false).isZero() : isSameDirection(machineConfiguration.getSpindleAxis(), getForwardDirection(_section))) ||
    settings.workPlaneMethod.optimizeType == OPTIMIZE_HEADS ||
    settings.workPlaneMethod.optimizeType == OPTIMIZE_TABLES ||
    settings.workPlaneMethod.optimizeType == OPTIMIZE_BOTH)) {
    _tcp = false;
  }
  return _tcp;
}
// <<<<< INCLUDED FROM include_files/defineWorkPlane.cpi
// >>>>> INCLUDED FROM include_files/getWorkPlaneMachineABC.cpi
validate(settings.machineAngles, "Setting 'machineAngles' is required but not defined.");
function getWorkPlaneMachineABC(_section, rotate) {
  var currentABC = isFirstSection() ? new Vector(0, 0, 0) : getCurrentABC();
  var abc = _section.getABCByPreference(machineConfiguration, _section.workPlane, currentABC, settings.machineAngles.controllingAxis, settings.machineAngles.type, settings.machineAngles.options);
  if (!isSameDirection(machineConfiguration.getDirection(abc), _section.workPlane.forward)) {
    error(localize("Orientation not supported."));
  }
  if (rotate) {
    if (settings.workPlaneMethod.optimizeType == undefined || settings.workPlaneMethod.useTiltedWorkplane) { // legacy
      var useTCP = false;
      var R = machineConfiguration.getRemainingOrientation(abc, _section.workPlane);
      setRotation(useTCP ? _section.workPlane : R);
    } else {
      if (!_section.isOptimizedForMachine()) {
        machineConfiguration.setToolLength(getSetting("workPlaneMethod.compensateToolLength", false) ? getBodyLength(_section.getTool()) : 0); // define the tool length for head adjustments
        _section.optimize3DPositionsByMachine(machineConfiguration, abc, settings.workPlaneMethod.optimizeType);
      }
    }
  }
  return abc;
}
// <<<<< INCLUDED FROM include_files/getWorkPlaneMachineABC.cpi
// >>>>> INCLUDED FROM include_files/positionABC.cpi
function positionABC(abc, force) {
  if (!machineConfiguration.isMultiAxisConfiguration()) {
    error("Function 'positionABC' can only be used with multi-axis machine configurations.");
  }
  if (typeof unwindABC == "function") {
    unwindABC(abc);
  }
  if (force) {
    forceABC();
  }
  var a = aOutput.format(abc.x);
  var b = bOutput.format(abc.y);
  var c = cOutput.format(abc.z);
  if (a || b || c) {
    writeRetract(Z);
    if (getSetting("retract.homeXY.onIndexing", false)) {
      writeRetract(settings.retract.homeXY.onIndexing);
    }
    onCommand(COMMAND_UNLOCK_MULTI_AXIS);
    gMotionModal.reset();
    writeBlock(gMotionModal.format(G.RAPID), a, b, c);
    setCurrentABC(abc); // required for machine simulation
    machineSimulation({a:abc.x, b:abc.y, c:abc.z, coordinates:MACHINE});
  }
}
// <<<<< INCLUDED FROM include_files/positionABC.cpi
// >>>>> INCLUDED FROM include_files/writeWCS.cpi
function writeWCS(section, wcsIsRequired) {
  if (section.workOffset != currentWorkOffset) {
    if (getSetting("workPlaneMethod.cancelTiltFirst", false) && wcsIsRequired) {
      cancelWorkPlane();
    }
    if (typeof forceWorkPlane == "function" && wcsIsRequired) {
      forceWorkPlane();
    }
    writeStartBlocks(wcsIsRequired, function () {
      // CUSTOM: during Continuous-pallet capture, build the G15 H<n> block via the
      // sentinel formatter so the per-pallet replay can increment the WCS number;
      // otherwise emit the kernel-formatted section.wcs unchanged.
      if (palletCapturing) {
        writeBlock(gFormat.format(G.WCS_SELECT), wcsH(section.workOffset), "(WCS# " + section.workOffset + ")");
      } else {
        writeBlock(section.wcs, "(WCS# " + section.workOffset + ")");
      }
    });
    currentWorkOffset = section.workOffset;
  }
}
// <<<<< INCLUDED FROM include_files/writeWCS.cpi
// >>>>> INCLUDED FROM include_files/writeToolCall.cpi
function writeToolCall(tool, insertToolCall) {
  if (!isFirstSection()) {
    writeStartBlocks(!getProperty("safeStartAllOperations") && insertToolCall, function () {
      writeRetract(Z); // write optional Z retract before tool change if safeStartAllOperations is enabled
    });
  }
  writeStartBlocks(insertToolCall, function () {
    writeRetract(Z);
    if (getSetting("retract.homeXY.onToolChange", false)) {
      writeRetract(settings.retract.homeXY.onToolChange);
    }
    if (!isFirstSection() && insertToolCall) {
      if (typeof forceWorkPlane == "function") {
        forceWorkPlane();
      }
      onCommand(COMMAND_COOLANT_OFF); // turn off coolant on tool change
      if (typeof disableLengthCompensation == "function") {
        disableLengthCompensation(false);
      }
    }

    if (tool.manualToolChange) {
      onCommand(COMMAND_STOP);
      writeComment("MANUAL TOOL CHANGE TO T" + toolFormat.format(tool.number));
    } else {
      if (!isFirstSection() && getProperty("optionalStop") && insertToolCall) {
        onCommand(COMMAND_OPTIONAL_STOP);
      }
      onCommand(COMMAND_LOAD_TOOL);
    }
  });
  if (typeof forceModals == "function" && (insertToolCall || getProperty("safeStartAllOperations"))) {
    forceModals();
  }
}
// <<<<< INCLUDED FROM include_files/writeToolCall.cpi
// >>>>> INCLUDED FROM include_files/startSpindle.cpi
function startSpindle(tool, insertToolCall) {
  if (tool.type != TOOL_PROBE) {
    var spindleSpeedIsRequired = insertToolCall || forceSpindleSpeed || isFirstSection() ||
      rpmFormat.areDifferent(getEffectiveSpindleRPM(spindleSpeed), sOutput.getCurrent()) ||
      (tool.clockwise != getPreviousSection().getTool().clockwise);

    writeStartBlocks(spindleSpeedIsRequired, function () {
      if (spindleSpeedIsRequired || operationNeedsSafeStart) {
        onCommand(COMMAND_START_SPINDLE);
      }
    });
  }
}
// <<<<< INCLUDED FROM include_files/startSpindle.cpi
// >>>>> INCLUDED FROM include_files/parametricFeeds.cpi
var activeMovements;
var currentFeedId;
validate(settings.parametricFeeds, "Setting 'parametricFeeds' is required but not defined.");
function initializeParametricFeeds(insertToolCall) {
  if (getProperty("useParametricFeed") && getParameter("operation-strategy") != "drill" && !currentSection.hasAnyCycle()) {
    if (!insertToolCall && activeMovements && (getCurrentSectionId() > 0) &&
      ((getPreviousSection().getPatternId() == currentSection.getPatternId()) && (currentSection.getPatternId() != 0))) {
      return; // use the current feeds
    }
  } else {
    activeMovements = undefined;
    return;
  }

  activeMovements = new Array();
  var movements = currentSection.getMovements();

  var id = 0;
  var activeFeeds = new Array();
  if (hasParameter("operation:tool_feedCutting")) {
    if (movements & ((1 << MOVEMENT_CUTTING) | (1 << MOVEMENT_LINK_TRANSITION) | (1 << MOVEMENT_EXTENDED))) {
      var feedContext = new FeedContext(id, localize("Cutting"), getParameter("operation:tool_feedCutting"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_CUTTING] = feedContext;
      if (!hasParameter("operation:tool_feedTransition")) {
        activeMovements[MOVEMENT_LINK_TRANSITION] = feedContext;
      }
      activeMovements[MOVEMENT_EXTENDED] = feedContext;
    }
    ++id;
    if (movements & (1 << MOVEMENT_PREDRILL)) {
      feedContext = new FeedContext(id, localize("Predrilling"), getParameter("operation:tool_feedCutting"));
      activeMovements[MOVEMENT_PREDRILL] = feedContext;
      activeFeeds.push(feedContext);
    }
    ++id;
  }
  if (hasParameter("operation:finishFeedrate")) {
    if (movements & (1 << MOVEMENT_FINISH_CUTTING)) {
      var feedContext = new FeedContext(id, localize("Finish"), getParameter("operation:finishFeedrate"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_FINISH_CUTTING] = feedContext;
    }
    ++id;
  } else if (hasParameter("operation:tool_feedCutting")) {
    if (movements & (1 << MOVEMENT_FINISH_CUTTING)) {
      var feedContext = new FeedContext(id, localize("Finish"), getParameter("operation:tool_feedCutting"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_FINISH_CUTTING] = feedContext;
    }
    ++id;
  }
  if (hasParameter("operation:tool_feedEntry")) {
    if (movements & (1 << MOVEMENT_LEAD_IN)) {
      var feedContext = new FeedContext(id, localize("Entry"), getParameter("operation:tool_feedEntry"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_LEAD_IN] = feedContext;
    }
    ++id;
  }
  if (hasParameter("operation:tool_feedExit")) {
    if (movements & (1 << MOVEMENT_LEAD_OUT)) {
      var feedContext = new FeedContext(id, localize("Exit"), getParameter("operation:tool_feedExit"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_LEAD_OUT] = feedContext;
    }
    ++id;
  }
  if (hasParameter("operation:noEngagementFeedrate")) {
    if (movements & (1 << MOVEMENT_LINK_DIRECT)) {
      var feedContext = new FeedContext(id, localize("Direct"), getParameter("operation:noEngagementFeedrate"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_LINK_DIRECT] = feedContext;
    }
    ++id;
  } else if (hasParameter("operation:tool_feedCutting") &&
             hasParameter("operation:tool_feedEntry") &&
             hasParameter("operation:tool_feedExit")) {
    if (movements & (1 << MOVEMENT_LINK_DIRECT)) {
      var feedContext = new FeedContext(id, localize("Direct"), Math.max(getParameter("operation:tool_feedCutting"), getParameter("operation:tool_feedEntry"), getParameter("operation:tool_feedExit")));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_LINK_DIRECT] = feedContext;
    }
    ++id;
  }
  if (hasParameter("operation:reducedFeedrate")) {
    if (movements & (1 << MOVEMENT_REDUCED)) {
      var feedContext = new FeedContext(id, localize("Reduced"), getParameter("operation:reducedFeedrate"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_REDUCED] = feedContext;
    }
    ++id;
  }
  if (hasParameter("operation:tool_feedRamp")) {
    if (movements & ((1 << MOVEMENT_RAMP) | (1 << MOVEMENT_RAMP_HELIX) | (1 << MOVEMENT_RAMP_PROFILE) | (1 << MOVEMENT_RAMP_ZIG_ZAG))) {
      var feedContext = new FeedContext(id, localize("Ramping"), getParameter("operation:tool_feedRamp"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_RAMP] = feedContext;
      activeMovements[MOVEMENT_RAMP_HELIX] = feedContext;
      activeMovements[MOVEMENT_RAMP_PROFILE] = feedContext;
      activeMovements[MOVEMENT_RAMP_ZIG_ZAG] = feedContext;
    }
    ++id;
  }
  if (hasParameter("operation:tool_feedPlunge")) {
    if (movements & (1 << MOVEMENT_PLUNGE)) {
      var feedContext = new FeedContext(id, localize("Plunge"), getParameter("operation:tool_feedPlunge"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_PLUNGE] = feedContext;
    }
    ++id;
  }
  if (true) { // high feed
    if ((movements & (1 << MOVEMENT_HIGH_FEED)) || (highFeedMapping != HIGH_FEED_NO_MAPPING)) {
      var feed;
      if (hasParameter("operation:highFeedrateMode") && getParameter("operation:highFeedrateMode") != "disabled") {
        feed = getParameter("operation:highFeedrate");
      } else {
        feed = this.highFeedrate;
      }
      var feedContext = new FeedContext(id, localize("High Feed"), feed);
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_HIGH_FEED] = feedContext;
      activeMovements[MOVEMENT_RAPID] = feedContext;
    }
    ++id;
  }
  if (hasParameter("operation:tool_feedTransition")) {
    if (movements & (1 << MOVEMENT_LINK_TRANSITION)) {
      var feedContext = new FeedContext(id, localize("Transition"), getParameter("operation:tool_feedTransition"));
      activeFeeds.push(feedContext);
      activeMovements[MOVEMENT_LINK_TRANSITION] = feedContext;
    }
    ++id;
  }

  for (var i = 0; i < activeFeeds.length; ++i) {
    var feedContext = activeFeeds[i];
    var feedDescription = typeof formatComment == "function" ? formatComment(feedContext.description) : feedContext.description;
    writeBlock(settings.parametricFeeds.feedAssignmentVariable + (settings.parametricFeeds.firstFeedParameter + feedContext.id) + "=" + feedFormat.format(feedContext.feed) + SP + feedDescription);
  }
}

function FeedContext(id, description, feed) {
  this.id = id;
  this.description = description;
  this.feed = feed;
}
// <<<<< INCLUDED FROM include_files/parametricFeeds.cpi
// >>>>> INCLUDED FROM include_files/coolant.cpi
var currentCoolantMode = COOLANT_OFF;
var coolantOff = undefined;
var isOptionalCoolant = false;
var forceCoolant = false;

function getCoolantLabel(coolant) {
  switch (coolant) {
  case COOLANT_OFF:                return "Coolant Off";
  case COOLANT_FLOOD:              return "Flood Coolant";
  case COOLANT_MIST:               return "Mist Coolant";
  case COOLANT_TOOL:               return "Through Spindle Coolant";
  case COOLANT_AIR:                return "Air Blast";
  case COOLANT_AIR_THROUGH_TOOL:   return "Air Through Tool";
  case COOLANT_SUCTION:            return "Suction";
  case COOLANT_FLOOD_MIST:         return "Flood + Mist";
  case COOLANT_FLOOD_THROUGH_TOOL: return "Flood + Through Spindle";
  default:                         return "Coolant";
  }
}

function setCoolant(coolant) {
  var coolantCodes = getCoolantCodes(coolant);
  if (Array.isArray(coolantCodes)) {
    var coolantLabel = formatComment(getCoolantLabel(coolant));
    writeStartBlocks(!isOptionalCoolant, function () {
      if (settings.coolant.singleLineCoolant) {
        writeBlock(coolantCodes.join(getWordSeparator()), coolantLabel);
      } else {
        for (var c in coolantCodes) {
          writeBlock(coolantCodes[c], parseInt(c) === 0 ? coolantLabel : "");
        }
      }
    });
    return undefined;
  }
  return coolantCodes;
}

function getCoolantCodes(coolant, format) {
  if (!getProperty("useCoolant", true)) {
    return undefined; // coolant output is disabled by property if it exists
  }
  isOptionalCoolant = false;
  if (typeof operationNeedsSafeStart == "undefined") {
    operationNeedsSafeStart = false;
  }
  var multipleCoolantBlocks = new Array(); // create a formatted array to be passed into the outputted line
  var coolants = settings.coolant.coolants;
  if (!coolants) {
    error(localize("Coolants have not been defined."));
  }
  if (tool.type && tool.type == TOOL_PROBE) { // avoid coolant output for probing
    coolant = COOLANT_OFF;
  }
  if (coolant == currentCoolantMode) {
    if (operationNeedsSafeStart && coolant != COOLANT_OFF) {
      isOptionalCoolant = true;
    } else if (!forceCoolant || coolant == COOLANT_OFF) {
      return undefined; // coolant is already active
    }
  }
  if ((coolant != COOLANT_OFF) && (currentCoolantMode != COOLANT_OFF) && (coolantOff != undefined) && !forceCoolant && !isOptionalCoolant) {
    if (Array.isArray(coolantOff)) {
      for (var i in coolantOff) {
        multipleCoolantBlocks.push(coolantOff[i]);
      }
    } else {
      multipleCoolantBlocks.push(coolantOff);
    }
  }
  forceCoolant = false;

  var m;
  var coolantCodes = {};
  for (var c in coolants) { // find required coolant codes into the coolants array
    if (coolants[c].id == coolant) {
      coolantCodes.on = coolants[c].on;
      if (coolants[c].off != undefined) {
        coolantCodes.off = coolants[c].off;
        break;
      } else {
        for (var i in coolants) {
          if (coolants[i].id == COOLANT_OFF) {
            coolantCodes.off = coolants[i].off;
            break;
          }
        }
      }
    }
  }
  if (coolant == COOLANT_OFF) {
    m = !coolantOff ? coolantCodes.off : coolantOff; // use the default coolant off command when an 'off' value is not specified
  } else {
    coolantOff = coolantCodes.off;
    m = coolantCodes.on;
  }

  if (!m) {
    onUnsupportedCoolant(coolant);
    m = 9;
  } else {
    if (Array.isArray(m)) {
      for (var i in m) {
        multipleCoolantBlocks.push(m[i]);
      }
    } else {
      multipleCoolantBlocks.push(m);
    }
    currentCoolantMode = coolant;
    for (var i in multipleCoolantBlocks) {
      if (typeof multipleCoolantBlocks[i] == "number") {
        multipleCoolantBlocks[i] = mFormat.format(multipleCoolantBlocks[i]);
      }
    }
    if (format == undefined || format) {
      return multipleCoolantBlocks; // return the single formatted coolant value
    } else {
      return m; // return unformatted coolant value
    }
  }
  return undefined;
}
// <<<<< INCLUDED FROM include_files/coolant.cpi
// >>>>> INCLUDED FROM include_files/smoothing.cpi
// collected state below, do not edit
validate(settings.smoothing, "Setting 'smoothing' is required but not defined.");
var smoothing = {
  cancel     : false, // cancel tool length prior to update smoothing for this operation
  isActive   : false, // the current state of smoothing
  isAllowed  : false, // smoothing is allowed for this operation
  isDifferent: false, // tells if smoothing levels/tolerances/both are different between operations
  level      : -1, // the active level of smoothing
  tolerance  : -1, // the current operation tolerance
  force      : false // smoothing needs to be forced out in this operation
};

function initializeSmoothing(_section) {
  var _section = _section !== undefined ? _section : currentSection;
  var smoothingSettings = settings.smoothing;
  var previousLevel = smoothing.level;
  var previousTolerance = xyzFormat.getResultingValue(smoothing.tolerance);

  // format threshold parameters
  var thresholdRoughing = xyzFormat.getResultingValue(smoothingSettings.thresholdRoughing);
  var thresholdSemiFinishing = xyzFormat.getResultingValue(smoothingSettings.thresholdSemiFinishing);
  var thresholdFinishing = xyzFormat.getResultingValue(smoothingSettings.thresholdFinishing);

  // determine new smoothing levels and tolerances
  smoothing.level = parseInt(_section.getProperty("useSmoothing"), 10);
  smoothing.level = isNaN(smoothing.level) ? -1 : smoothing.level;
  smoothing.tolerance = xyzFormat.getResultingValue(Math.max(_section.getParameter("operation:tolerance", thresholdFinishing), 0));

  if (smoothing.level == 9999) {
    if (smoothingSettings.autoLevelCriteria == "stock") { // determine auto smoothing level based on stockToLeave
      var stockToLeave = xyzFormat.getResultingValue(_section.getParameter("operation:stockToLeave", _section.getParameter("operation:verticalStockToLeave", 0)));
      var verticalStockToLeave = xyzFormat.getResultingValue(_section.getParameter("operation:verticalStockToLeave", stockToLeave));
      if (((stockToLeave >= thresholdRoughing) && (verticalStockToLeave >= thresholdRoughing)) || _section.getParameter("operation:strategy", "") == "face") {
        smoothing.level = smoothingSettings.roughing; // set roughing level
      } else {
        if (((stockToLeave >= thresholdSemiFinishing) && (stockToLeave < thresholdRoughing)) &&
          ((verticalStockToLeave >= thresholdSemiFinishing) && (verticalStockToLeave < thresholdRoughing))) {
          smoothing.level = smoothingSettings.semi; // set semi level
        } else if (((stockToLeave >= thresholdFinishing) && (stockToLeave < thresholdSemiFinishing)) &&
          ((verticalStockToLeave >= thresholdFinishing) && (verticalStockToLeave < thresholdSemiFinishing))) {
          smoothing.level = smoothingSettings.semifinishing; // set semi-finishing level
        } else {
          smoothing.level = smoothingSettings.finishing; // set finishing level
        }
      }
    } else { // detemine auto smoothing level based on operation tolerance instead of stockToLeave
      if (smoothing.tolerance >= thresholdRoughing || _section.getParameter("operation:strategy", "") == "face") {
        smoothing.level = smoothingSettings.roughing; // set roughing level
      } else {
        if (((smoothing.tolerance >= thresholdSemiFinishing) && (smoothing.tolerance < thresholdRoughing))) {
          smoothing.level = smoothingSettings.semi; // set semi level
        } else if (((smoothing.tolerance >= thresholdFinishing) && (smoothing.tolerance < thresholdSemiFinishing))) {
          smoothing.level = smoothingSettings.semifinishing; // set semi-finishing level
        } else {
          smoothing.level = smoothingSettings.finishing; // set finishing level
        }
      }
    }
  }

  if (smoothing.level == -1) { // useSmoothing is disabled
    smoothing.isAllowed = false;
  } else {
    smoothing.isAllowed = !(_section.getTool().type == TOOL_PROBE || isDrillingCycle(_section)) || (_section.isConnectionSection && _section.isConnectionSection() && _section.isMultiAxis());
    if (isFirstSection()) {
      smoothing.isActive = undefined;
    }
  }
  if (!smoothing.isAllowed) {
    smoothing.level = -1;
    smoothing.tolerance = -1;
  }

  switch (smoothingSettings.differenceCriteria) {
  case "level":
    smoothing.isDifferent = smoothing.level != previousLevel;
    break;
  case "tolerance":
    smoothing.isDifferent = smoothing.tolerance != previousTolerance;
    break;
  case "both":
    smoothing.isDifferent = smoothing.level != previousLevel || smoothing.tolerance != previousTolerance;
    break;
  default:
    error(localize("Unsupported smoothing criteria."));
    return;
  }

  // tool length compensation needs to be canceled when smoothing state/level changes
  if (smoothingSettings.cancelCompensation) {
    smoothing.cancel = !isFirstSection() && smoothing.isDifferent;
  }
}
// <<<<< INCLUDED FROM include_files/smoothing.cpi
// >>>>> INCLUDED FROM include_files/writeProgramHeader.cpi
// >>> SHOP_JOKES_BEGIN (rewritten by tools/refresh-jokes.ps1 -- edit the prompt there, not this array)
var SHOP_JOKES = [
  "tight tolerances and loose morals -- the shop motto",
  "she said it was too deep. i said thats what the boring bar is for",
  "run it balls out and blame the operator",
  "i like my finishes fine and my jokes coarse",
  "measure twice, cuss once",
  "if it aint leaking coolant it aint trying",
  "hard jaws, soft hands, questionable decisions",
  "the boring bar gets more action than most guys on this floor",
  "it aint the size of the tool, its how you hold it",
  "back it off and try again, works every time",
  "always check your runout before you go too deep",
  "running dry is for amateurs",
  "sometimes you just gotta grab it and twist",
  "the tighter the fit the more satisfying the press",
  "full depth on the first pass, cowboy style",
  "i like my coolant like my humor - dirty and recycled",
  "the scrap bin is where good intentions go to die",
  "nice depth, shame about the finish",
  "machinists dont retire, they just run out of feedrate",
  "experience is just scar tissue and chip burns",
  "zero your z like youre committing to the relationship",
  "one day ill write an appropriate comment. today is not that day",
  "always chamfer your entry point, in machining and in life",
  "if the vise is shaking, tighten it. applies to most things",
  // endmill deflection from cutting forces bows the tool outward, leaving an unintended radius or extra material -- reframing tool failure as a gift
  "its not deflection, its a bonus radius",
  "smooth operation requires plenty of lubrication",
  "a clean machine is a sign that something went very wrong",
  "if you can hear the insert screaming its already too late",
  "nothing says good morning like a face mill at full width",
  "the tool path looked great in simulation. the part disagreed",
  "only thing longer than setup is the argument about it",
  "i cleaned up once, couldnt find anything for a week",
  "trust the print, verify the print, then ignore it and measure",
  "paul approved this program. all complaints go to paul",
  "dedicated to paul, who still insists metric is a conspiracy",
  "she wanted perfect concentricity. i said define perfect",
  "good machinists make it work, paul makes it an adventure",
  "the drawings say 0.001. the machinist says good luck with that",
  "i dont need the manual. i need a prayer and a dial indicator",
  "chips everywhere is the machinists confetti",
  "another day, another hole that wasnt in the print",
  "if it fits its right. if it doesnt, its character",
  "she said tighten up your tolerances. i said you tighten up",
  "my chip load is aggressive, just like my personality",
  "if it vibrates its telling you something. usually goodbye",
  "the endmill said no more. the program said yes anyway",
  "she said go deeper. the z limit had other plans",
  "a gentle touch and high rpm, thats all i ask",
  "chatter is just the machine asking you to slow down. i dont.",
  "high speed opinions are just as dull as high speed steel",
  "the best coolant is the kind that keeps flowing, same with beer",
  "they called it a feature. the customer called it wrong",
  "she said do it in one pass. we dont talk about that part anymore",
  "she said the finish was too rough. i said so is life",
  "nothing humbles a machinist like a broken tap in an h7 bore",
  "the engineer said hold 0.0005. the machinist said hold this",
  "my collet holds tighter than my ex. both still leave marks",
  "the g-code ran clean. the part looked like it had opinions",
  "she asked what the chatter was about. the machine answered",
  "paul says its close enough. paul is always wrong.",
  "ran the numbers. the numbers disagreed with the part",
  "90 percent of machining is patience. the other 10 is profanity",
  "no such thing as too much clearance, said no one with a broken tool",
  "tight fit, long reach, no backup plan -- typical tuesday",
  "she said use a bigger tool. i said i am using a bigger tool",
  "the part print was clear. the machinist read a different print",
  "every crash is just an unplanned rapid move",
  "its all in the wrist, whether youre tapping or lying to the boss",
  "good chips are curly. bad chips are all over the operator",
  "she said take it slow on entry. i said too late",
  // peck depth = how far each drill stroke goes before retracting. too aggressive snaps the drill -- hence the language
  "the peck depth was aggressive. so was the language after",
  "i asked the inspector if it was good. he laughed",
  "if the part talks back, you are in chatter or management",
  "she wanted it honed. i said this is a machine shop, not a spa",
  "the tolerance stack said one thing. the assembly said nope",
  "i dont always tap blind holes. but when i do, i break the tap",
  "paul set the tool length by feel. we felt it too.",
  "the part was perfect until someone measured it",
  "she said the runout was fine. she was lying",
  "every good machinist has a story about a tap and an apology",
  "the collet chuck is tight. unlike the tolerances after lunch",
  "she called it a press fit. i called it not coming apart ever",
  "when the alarm goes off it is usually pauls fault",
  "the program was flawless. the setup was paul.",
  "she said how did it come out. i said proudly",
  "the part needs a second op. the second op needs a third",
  "ran it at full feedrate. results varied. mostly downward.",
  "the surface finish callout is optimistic at best",
  "she said clean up your work area. i said this is the clean version",
  "three things i hate: dull inserts, metric conversions, and mondays",
  "the fixture was solid. the part less so.",
  "tool life is a suggestion, not a guarantee",
  "the endmill walked. followed by the part, the setup, and my dignity",
  "she said prove it. the surface plate disagreed",
  "the best part is the one you dont have to make again",
  "every tap in a blind hole is a gamble and i love to gamble",
  "the part drawing had no tolerances. we made up our own.",
  "she said center it better. the indicator said 0.003. we argued.",
  "there are two types of machinists: those who crash and liars",
  "the machine is not haunted. it just sounds that way on night shift",
  "paul went home early. the scrap count immediately dropped.",
  "the insert lasted 47 minutes. paul lasted less.",
  "a good finish starts with a sharp tool and ends with lying to QC",
  "she said are you done yet. i said define done.",
  "every time the machine hums, something expensive is about to happen",
  "she said work smarter not harder. the chips disagreed.",
  "the operator error light exists for a reason. we call it paul",
  "sometimes the best programming move is the undo button",
  "she said is that within tolerance. i said it depends who is asking",
  "the part is in the scrap bin. the paperwork says it shipped.",
  "she said use the ball endmill. i had no argument with that.",
  "face milling - when you just want to ruin everything fast",
  "they said leave some material for finishing. i finished it.",
  "she asked what the part was for. i said dont ask.",
  "every time i say last pass, i lie",
  "if it moves and it shouldnt, more clamps. otherwise, call paul",
  "we call it a demo part. the customer calls it a crime scene."
];
// <<< SHOP_JOKES_END

function writeAxisZeroLocations() {
  var axes = [
    {label: "X", prop: "xZeroLocation"},
    {label: "Y", prop: "yZeroLocation"},
    {label: "Z", prop: "zZeroLocation"}
  ];
  for (var i = 0; i < axes.length; ++i) {
    var val = String(getProperty(axes[i].prop)).trim();
    if (val) {
      writeComment(axes[i].label + ": " + val);
    }
  }
  writeln("");
}

function writeShopJoke() {
  if (!getProperty("writeShopJoke")) {
    return;
  }
  if (typeof SHOP_JOKES != "object" || !SHOP_JOKES || !SHOP_JOKES.length) {
    return;
  }
  var joke = SHOP_JOKES[Math.floor(Math.random() * SHOP_JOKES.length)];
  if (joke) {
    writeln("");
    writeComment(joke);
    writeln("");
  }
}

// CUSTOM: numeric sort key for tool-list grouping (lower = earlier in header).
// Within each group tools are further sorted by tool number.
function getToolTypeSortKey(t) {
  if (t == TOOL_MILLING_END_FLAT || t == TOOL_MILLING_END_BALL || t == TOOL_MILLING_END_BULLNOSE) { return 0; } // general end mills
  if (t == TOOL_MILLING_FACE)                                                                       { return 1; } // face mills
  if (t == TOOL_MILLING_SLOT   || t == TOOL_MILLING_RADIUS  || t == TOOL_MILLING_CHAMFER ||
      t == TOOL_MILLING_DOVETAIL || t == TOOL_MILLING_TAPERED || t == TOOL_MILLING_LOLLIPOP ||
      t == TOOL_MILLING_FORM   || t == TOOL_MILLING_THREAD)                                        { return 2; } // specialty mills
  if (t == TOOL_DRILL || t == TOOL_DRILL_SPOT || t == TOOL_DRILL_CENTER || t == TOOL_DRILL_BLOCK)  { return 3; } // drills
  if (t == TOOL_COUNTER_BORE)                                                                       { return 4; } // counterbores
  if (t == TOOL_COUNTER_SINK)                                                                       { return 5; } // countersinks
  if (t == TOOL_TAP_RIGHT_HAND)                                                                     { return 6; } // taps RH
  if (t == TOOL_TAP_LEFT_HAND)                                                                      { return 7; } // taps LH
  if (t == TOOL_REAMER)                                                                             { return 8; } // reamers
  if (t == TOOL_BORING_BAR)                                                                         { return 9; } // boring bars
  if (t == TOOL_PROBE)                                                                              { return 10; } // probes
  return 11;
}

function writeProgramHeader() {
  // dump machine configuration
  var vendor = machineConfiguration.getVendor();
  var model = machineConfiguration.getModel();
  var mDescription = machineConfiguration.getDescription();
  if (getProperty("writeMachine") && (vendor || model || mDescription)) {
    writeComment(localize("Machine"));
    if (vendor) {
      writeComment("  " + localize("vendor") + ": " + vendor);
    }
    if (model) {
      writeComment("  " + localize("model") + ": " + model);
    }
    if (mDescription) {
      writeComment("  " + localize("description") + ": " + mDescription);
    }
    writeln("");
  }

  // dump tool information
  if (getProperty("writeTools")) {
    writeComment("Tools");
    var zRanges = {};
    if (is3D()) {
      var numberOfSections = getNumberOfSections();
      for (var i = 0; i < numberOfSections; ++i) {
        var section = getSection(i);
        var zRange = section.getGlobalZRange();
        var tool = section.getTool();
        if (zRanges[tool.number]) {
          zRanges[tool.number].expandToRange(zRange);
        } else {
          zRanges[tool.number] = zRange;
        }
      }
    }
    var tools = getToolTable();
    if (tools.getNumberOfTools() > 0) {
      // CUSTOM: sort by type group then by tool number before building the header.
      var toolArray = [];
      for (var i = 0; i < tools.getNumberOfTools(); ++i) { toolArray.push(tools.getTool(i)); }
      toolArray.sort(function(a, b) {
        var ka = getToolTypeSortKey(a.type), kb = getToolTypeSortKey(b.type);
        return (ka != kb) ? (ka - kb) : (a.diameter - b.diameter);
      });
      // First pass: collect components and compute column widths for alignment.
      var rows = [];
      var w = [0, 0, 0, 0]; // tStr, friendly|decimal, [decimal], typeName
      for (var i = 0; i < toolArray.length; ++i) {
        var tool = toolArray[i];
        var c = getToolComponents(tool);
        var col0 = c.tStr;
        var col1 = c.friendly || "";
        var col2 = "[" + c.decimal + "]";
        var col3 = c.typeName;
        var col4 = c.extras.join(" ");
        var col5 = zRanges[tool.number] ? "ZMIN=" + xyzFormat.format(zRanges[tool.number].getMinimum()) : "";
        rows.push([col0, col1, col2, col3, col5, col4]);
        w[0] = Math.max(w[0], col0.length);
        w[1] = Math.max(w[1], col1.length);
        w[2] = Math.max(w[2], col2.length);
        w[3] = Math.max(w[3], col3.length);
      }
      // Second pass: emit column-aligned comment lines.
      for (var i = 0; i < rows.length; ++i) {
        var r = rows[i];
        var line = padRight(r[0], w[0]) + "  " + padRight(r[1], w[1]) + "  " + padRight(r[2], w[2]);
        line += "  " + padRight(r[3], w[3]);
        if (r[4]) { line += "  " + r[4]; }
        if (r[5]) { line += "  " + r[5]; }
        writeComment(line.replace(/ +$/, ""));
      }
    }
    writeln("");
  }
}
// <<<<< INCLUDED FROM include_files/writeProgramHeader.cpi
// >>>>> INCLUDED FROM include_files/subprograms.cpi
var NONE = 0x0000;
var PATTERNS = 0x0001;
var CYCLES = 0x0010;
var ALLOPERATIONS = 0x0100;
var subroutineBitmasks = {
  none         : NONE,
  patterns     : PATTERNS,
  cycles       : CYCLES,
  allOperations: ALLOPERATIONS,
  allPatterns  : PATTERNS + ALLOPERATIONS,
  all          : PATTERNS + CYCLES + ALLOPERATIONS
};

var SUB_UNKNOWN = 0;
var SUB_PATTERN = 1;
var SUB_CYCLE = 2;

// collected state below, do not edit
validate(settings.subprograms, "Setting 'subprograms' is required but not defined.");
var subprogramState = {
  subprograms            : [],          // Redirection buffer
  newSubprogram          : false,       // Indicate if the current subprogram is new to definedSubprograms
  currentSubprogram      : 0,           // The current subprogram number
  lastSubprogram         : undefined,   // The last subprogram number
  definedSubprograms     : new Array(), // A collection of pattern and cycle subprograms
  saveShowSequenceNumbers: "",          // Used to store pre-condition of "showSequenceNumbers"
  cycleSubprogramIsActive: false,       // Indicate if it's handling a cycle subprogram
  patternIsActive        : false,       // Indicate if it's handling a pattern subprogram
  incrementalSubprogram  : false,       // Indicate if the current subprogram needs to go incremental mode
  incrementalMode        : false,       // Indicate if incremental mode is on
  mainProgramNumber      : undefined,   // The main program number
  // CUSTOM: tracks whether subprogramStart() currently has a subprogram redirection
  // open. Used instead of isRedirecting() so subprogramEnd() only closes its OWN
  // redirection and not an outer body buffer (Continuous pallet mode wraps the whole
  // body in a redirection, which would otherwise be stolen here).
  redirectActive         : false
};

function subprogramResolveSetting(_setting, _val, _comment) {
  if (typeof _setting == "string") {
    return formatWords(_setting.toString().replace("%currentSubprogram", subprogramState.currentSubprogram), (_comment ? formatComment(_comment) : ""));
  } else {
    return formatWords(_setting + (_val ? settings.subprograms.format.format(_val) : ""), (_comment ? formatComment(_comment) : ""));
  }
}

/**
 * Start to redirect buffer to subprogram.
 * @param {Vector} initialPosition Initial position
 * @param {Vector} abc Machine axis angles
 * @param {boolean} incremental If the subprogram needs to go incremental mode
 */
function subprogramStart(initialPosition, abc, incremental) {
  // CUSTOM: pause whichever whole-body capture is active (Continuous pallet or
  // subroutine output) - flush + release the single redirection so this subprogram
  // can use it. Resumed in subprogramEnd. Both are no-ops when not capturing.
  palletBodyFlush();
  subBodyFlush();
  var comment = getParameter("operation-comment", "");
  var startBlock;
  if (getProperty("useFilesForSubprograms")) {
    var _fileName = subprogramState.currentSubprogram;
    var subprogramExtension = extension;
    if (settings.subprograms.files) {
      if (settings.subprograms.files.prefix != undefined) {
        _fileName = subprogramResolveSetting(settings.subprograms.files.prefix, subprogramState.currentSubprogram);
      }
      if (settings.subprograms.files.extension) {
        subprogramExtension = settings.subprograms.files.extension;
      }
    }
    var path = FileSystem.getCombinedPath(FileSystem.getFolderPath(getOutputPath()), _fileName + "." + subprogramExtension);
    redirectToFile(path);
    startBlock = subprogramResolveSetting(settings.subprograms.startBlock.files, subprogramState.currentSubprogram, comment);
  } else {
    redirectToBuffer();
    startBlock = subprogramResolveSetting(settings.subprograms.startBlock.embedded, subprogramState.currentSubprogram, comment);
  }
  subprogramState.redirectActive = true; // CUSTOM: a subprogram redirection is now open (see subprogramEnd)
  writeln(startBlock);

  subprogramState.saveShowSequenceNumbers = getProperty("showSequenceNumbers", undefined);
  if (subprogramState.saveShowSequenceNumbers != undefined) {
    setProperty("showSequenceNumbers", "false");
  }
  if (incremental) {
    setAbsIncMode(true, initialPosition, abc);
  }
  if (typeof gPlaneModal != "undefined" && typeof gMotionModal != "undefined") {
    forceModals(gPlaneModal, gMotionModal);
  }
}

/** Output the command for calling a subprogram by its subprogram number. */
function subprogramCall() {
  var callBlock;
  if (getProperty("useFilesForSubprograms")) {
    callBlock = subprogramResolveSetting(settings.subprograms.callBlock.files, subprogramState.currentSubprogram);
  } else {
    callBlock = subprogramResolveSetting(settings.subprograms.callBlock.embedded, subprogramState.currentSubprogram);
  }
  // CUSTOM: echo the operation's working feedrate next to the call. With subroutines the
  // F word only appears inside the subprogram body at the bottom of the file, so repeating
  // it here keeps the header section readable for sanity-checking the program.
  writeBlock(callBlock, getOperationFeedComment()); // call subprogram
}

// CUSTOM: build the feed-rate comment for a subprogram call line, showing IPM, IPR, and IPT
// (or MM/MIN, MM/REV, MM/T in metric) so the header is self-contained for sanity-checking
// without digging into the subprogram body. The call is written before the toolpath is
// processed, so cycle.feedrate is not available; feeds are derived from section parameters
// or tool properties. Tapping bypasses the parameter lookup entirely -- Fusion computes
// tapping feed from pitch x RPM and does not populate tool_feedPlunge for taps.
//
// ipm: per-min feed as actually programmed (scaled for maximumSpindleRPM cap if active)
// ipr: per-rev feed (ipm / effective-RPM, or pitch for taps)
// ipt: per-tooth chip load (ipm / (effective-RPM * flutes)); omitted when flutes == 0
function getOperationFeedComment() {
  var tool      = currentSection.getTool();
  var effRPM    = getEffectiveSpindleRPM(spindleSpeed); // capped RPM
  var _perRev   = (currentSection.feedMode == FEED_PER_REVOLUTION);
  var ipm, ipr;

  if (tool.type == TOOL_TAP_RIGHT_HAND || tool.type == TOOL_TAP_LEFT_HAND) {
    // Tapping: feedrate = pitch * RPM; pitch is also the per-rev value.
    ipm = tool.getTappingFeedrate() * spindleSpeedScale; // pitch * capped RPM
    ipr = tool.getThreadPitch();
  } else {
    var param = currentSection.hasAnyCycle() ? "operation:tool_feedPlunge" : "operation:tool_feedCutting";
    if (!currentSection.hasParameter(param)) {
      param = "operation:tool_feedCutting";
    }
    if (!currentSection.hasParameter(param)) {
      return ""; // no feed to report (e.g. probing)
    }
    var feed = currentSection.getParameter(param);
    if (_perRev) {
      ipr = feed;
      ipm = (effRPM > 0) ? ipr * effRPM : 0;
    } else {
      ipm = feed * spindleSpeedScale;
      ipr = (effRPM > 0) ? ipm / effRPM : 0;
    }
  }

  if (!ipm && !ipr) { return ""; }

  var flutes = tool.getNumberOfFlutes();
  // IPT is meaningful for milling cutters; skip it for drills and taps (chip load per flute
  // doesn't apply the same way, and the number is misleading for hole-making tools).
  var isTapOrDrill = (tool.type == TOOL_TAP_RIGHT_HAND || tool.type == TOOL_TAP_LEFT_HAND ||
                      isDrillFamily(tool.type));
  var ipt = (!isTapOrDrill && flutes > 0 && effRPM > 0) ? (ipm / (effRPM * flutes)) : 0;

  var lMin   = (unit == MM) ? "MM/MIN" : "IPM";
  var lRev   = (unit == MM) ? "MM/REV" : "IPR";
  var lTooth = (unit == MM) ? "MM/T"   : "IPT";

  var s = "Feed: " + feedFormat.format(ipm) + " " + lMin;
  s +=   " / " + pitchFormat.format(ipr) + " " + lRev;
  if (ipt) {
    s += " / " + pitchFormat.format(ipt) + " " + lTooth;
  }
  return formatComment(s);
}

/** End of subprogram and close redirection. */
function subprogramEnd() {
  // CUSTOM: guard on our own redirectActive flag rather than isRedirecting(), so an
  // outer body redirection (Continuous pallet capture) is never closed here. This is
  // called every onSectionEnd (and at cycle boundaries) including for sections that
  // opened no subprogram, so it must do nothing unless subprogramStart opened one.
  if (subprogramState.redirectActive) {
    if (subprogramState.newSubprogram) {
      var finalPosition = getFramePosition(currentSection.getFinalPosition());
      var abc;
      if (currentSection.isMultiAxis() && machineConfiguration.isMultiAxisConfiguration()) {
        abc = currentSection.getFinalToolAxisABC();
      } else {
        abc = getCurrentDirection();
      }
      setAbsIncMode(false, finalPosition, abc);

      if (getProperty("useFilesForSubprograms")) {
        var endBlockFiles = subprogramResolveSetting(settings.subprograms.endBlock.files);
        writeln(endBlockFiles);
      } else {
        var endBlockEmbedded = subprogramResolveSetting(settings.subprograms.endBlock.embedded);
        writeln(endBlockEmbedded);
        writeln("");
        subprogramState.subprograms += getRedirectionBuffer();
      }
    }
    forceAny();
    subprogramState.newSubprogram = false;
    subprogramState.cycleSubprogramIsActive = false;
    if (subprogramState.saveShowSequenceNumbers != undefined) {
      setProperty("showSequenceNumbers", subprogramState.saveShowSequenceNumbers);
    }
    closeRedirection();
    subprogramState.redirectActive = false; // CUSTOM: our subprogram redirection is closed
    palletBodyResume(); // CUSTOM: resume whole-body capture (pallet or subroutine) paused in subprogramStart
    subBodyResume();
  }
}

/** Returns true if the spatial vectors are significantly different. */
function areSpatialVectorsDifferent(_vector1, _vector2) {
  return (xyzFormat.getResultingValue(_vector1.x) != xyzFormat.getResultingValue(_vector2.x)) ||
    (xyzFormat.getResultingValue(_vector1.y) != xyzFormat.getResultingValue(_vector2.y)) ||
    (xyzFormat.getResultingValue(_vector1.z) != xyzFormat.getResultingValue(_vector2.z));
}

/** Returns true if the spatial boxes are a pure translation. */
function areSpatialBoxesTranslated(_box1, _box2) {
  return !areSpatialVectorsDifferent(Vector.diff(_box1[1], _box1[0]), Vector.diff(_box2[1], _box2[0])) &&
    !areSpatialVectorsDifferent(Vector.diff(_box2[0], _box1[0]), Vector.diff(_box2[1], _box1[1]));
}

/** Returns true if the spatial boxes are same. */
function areSpatialBoxesSame(_box1, _box2) {
  return !areSpatialVectorsDifferent(_box1[0], _box2[0]) && !areSpatialVectorsDifferent(_box1[1], _box2[1]);
}

/**
 * Search defined pattern subprogram by the given id.
 * @param {number} subprogramId Subprogram Id
 * @returns {Object} Returns defined subprogram if found, otherwise returns undefined
 */
function getDefinedPatternSubprogram(subprogramId) {
  for (var i = 0; i < subprogramState.definedSubprograms.length; ++i) {
    if ((SUB_PATTERN == subprogramState.definedSubprograms[i].type) && (subprogramId == subprogramState.definedSubprograms[i].id)) {
      return subprogramState.definedSubprograms[i];
    }
  }
  return undefined;
}

/**
 * Search defined cycle subprogram pattern by the given id, initialPosition, finalPosition.
 * @param {number} subprogramId Subprogram Id
 * @param {Vector} initialPosition Initial position of the cycle
 * @param {Vector} finalPosition Final position of the cycle
 * @returns {Object} Returns defined subprogram if found, otherwise returns undefined
 */
function getDefinedCycleSubprogram(subprogramId, initialPosition, finalPosition) {
  for (var i = 0; i < subprogramState.definedSubprograms.length; ++i) {
    if ((SUB_CYCLE == subprogramState.definedSubprograms[i].type) && (subprogramId == subprogramState.definedSubprograms[i].id) &&
        !areSpatialVectorsDifferent(initialPosition, subprogramState.definedSubprograms[i].initialPosition) &&
        !areSpatialVectorsDifferent(finalPosition, subprogramState.definedSubprograms[i].finalPosition)) {
      return subprogramState.definedSubprograms[i];
    }
  }
  return undefined;
}

/**
 * Creates and returns new defined subprogram
 * @param {Section} section The section to create subprogram
 * @param {number} subprogramId Subprogram Id
 * @param {number} subprogramType Subprogram type, can be SUB_UNKNOWN, SUB_PATTERN or SUB_CYCLE
 * @param {Vector} initialPosition Initial position
 * @param {Vector} finalPosition Final position
 * @returns {Object} Returns new defined subprogram
 */
function defineNewSubprogram(section, subprogramId, subprogramType, initialPosition, finalPosition) {
  // determine if this is valid for creating a subprogram
  isValid = subprogramIsValid(section, subprogramId, subprogramType);
  var subprogram = isValid ? subprogram = ++subprogramState.lastSubprogram : undefined;
  subprogramState.definedSubprograms.push({
    type           : subprogramType,
    id             : subprogramId,
    subProgram     : subprogram,
    isValid        : isValid,
    initialPosition: initialPosition,
    finalPosition  : finalPosition
  });
  return subprogramState.definedSubprograms[subprogramState.definedSubprograms.length - 1];
}

/** Returns true if the given section is a pattern **/
function isPatternOperation(section) {
  return section.isPatterned && section.isPatterned();
}

/** Returns true if the given section is a cycle operation **/
function isCycleOperation(section, minimumCyclePoints) {
  return section.doesStrictCycle &&
  (section.getNumberOfCycles() == 1) && (section.getNumberOfCyclePoints() >= minimumCyclePoints);
}

/** Returns true if the subroutine bit flag is enabled **/
function isSubProgramEnabledFor(subroutine) {
  return subroutineBitmasks[getProperty("useSubroutines")] & subroutine;
}

/**
 * Define subprogram based on the property "useSubroutines"
 * @param {Vector} _initialPosition Initial position
 * @param {Vector} _abc Machine axis angles
 */
function subprogramDefine(_initialPosition, _abc) {
  if (isSubProgramEnabledFor(NONE)) {
    // Return early
    return;
  }

  if (subprogramState.lastSubprogram == undefined) { // initialize first subprogram number
    if (settings.subprograms.initialSubprogramNumber == undefined) {
      try {
        subprogramState.lastSubprogram = getAsInt(programName);
        subprogramState.mainProgramNumber = subprogramState.lastSubprogram; // mainProgramNumber must be a number
      } catch (e) {
        error(localize("Program name must be a number when using subprograms."));
        return;
      }
    } else {
      subprogramState.lastSubprogram = settings.subprograms.initialSubprogramNumber - 1;
      // if programName is a string set mainProgramNumber to undefined, if programName is a number set mainProgramNumber to programName
      subprogramState.mainProgramNumber = (!isNaN(programName) && !isNaN(parseInt(programName, 10))) ? getAsInt(programName) : undefined;
    }
  }

  // convert patterns into subprograms
  subprogramState.patternIsActive = false;
  if (isSubProgramEnabledFor(PATTERNS) && isPatternOperation(currentSection)) {
    var subprogramId = currentSection.getPatternId();
    var subprogramType = SUB_PATTERN;
    var subprogramDefinition = getDefinedPatternSubprogram(subprogramId);

    subprogramState.newSubprogram = !subprogramDefinition;
    if (subprogramState.newSubprogram) {
      subprogramDefinition = defineNewSubprogram(currentSection, subprogramId, subprogramType, _initialPosition, _initialPosition);
    }

    subprogramState.currentSubprogram = subprogramDefinition.subProgram;
    if (subprogramDefinition.isValid) {
      // make sure Z-position is output prior to subprogram call
      var z = zOutput.format(_initialPosition.z);
      if (!state.retractedZ && z) {
        validate(!validateLengthCompensation || state.lengthCompensationActive, "Tool length compensation is not active."); // make sure that length compensation is enabled
        var block = "";
        if (typeof gAbsIncModal != "undefined") {
          block += gAbsIncModal.format(G.ABSOLUTE);
        }
        if (typeof gPlaneModal != "undefined") {
          block += gPlaneModal.format(G.PLANE_XY);
        }
        writeBlock(block);
        zOutput.reset();
        invokeOnRapid(xOutput.getCurrent(), yOutput.getCurrent(), _initialPosition.z);
      }

      // call subprogram
      subprogramCall();
      subprogramState.patternIsActive = true;

      if (subprogramState.newSubprogram) {
        subprogramStart(_initialPosition, _abc, subprogramState.incrementalSubprogram);
      } else {
        skipRemainingSection();
        setCurrentPosition(getFramePosition(currentSection.getFinalPosition()));
      }
    }
  }

  // Patterns are not used, check other cases
  if (!subprogramState.patternIsActive) {
    // Output cycle operation as subprogram
    if (isSubProgramEnabledFor(CYCLES) && isCycleOperation(currentSection, settings.subprograms.minimumCyclePoints)) {
      var finalPosition = getFramePosition(currentSection.getFinalPosition());
      var subprogramId = currentSection.getNumberOfCyclePoints();
      var subprogramType = SUB_CYCLE;
      var subprogramDefinition = getDefinedCycleSubprogram(subprogramId, _initialPosition, finalPosition);
      subprogramState.newSubprogram = !subprogramDefinition;
      if (subprogramState.newSubprogram) {
        subprogramDefinition = defineNewSubprogram(currentSection, subprogramId, subprogramType, _initialPosition, finalPosition);
      }
      subprogramState.currentSubprogram = subprogramDefinition.subProgram;
      subprogramState.cycleSubprogramIsActive = subprogramDefinition.isValid;
    }

    // Neither patterns and cycles are used, check other operations
    if (!subprogramState.cycleSubprogramIsActive && isSubProgramEnabledFor(ALLOPERATIONS)) {
      // Output all operations as subprograms
      subprogramState.currentSubprogram = ++subprogramState.lastSubprogram;
      if (subprogramState.mainProgramNumber != undefined && (subprogramState.currentSubprogram == subprogramState.mainProgramNumber)) {
        subprogramState.currentSubprogram = ++subprogramState.lastSubprogram; // avoid using main program number for current subprogram
      }
      subprogramCall();
      subprogramState.newSubprogram = true;
      subprogramStart(_initialPosition, _abc, false);
    }
  }
}

/**
 * Determine if this is valid for creating a subprogram
 * @param {Section} section The section to create subprogram
 * @param {number} subprogramId Subprogram Id
 * @param {number} subprogramType Subprogram type, can be SUB_UNKNOWN, SUB_PATTERN or SUB_CYCLE
 * @returns {boolean} If this is valid for creating a subprogram
 */
function subprogramIsValid(_section, subprogramId, subprogramType) {
  var sectionId = _section.getId();
  var numberOfSections = getNumberOfSections();
  var validSubprogram = subprogramType != SUB_CYCLE;

  var masterPosition = new Array();
  masterPosition[0] = getFramePosition(_section.getInitialPosition());
  masterPosition[1] = getFramePosition(_section.getFinalPosition());
  var tempBox = _section.getBoundingBox();
  var masterBox = new Array();
  masterBox[0] = getFramePosition(tempBox[0]);
  masterBox[1] = getFramePosition(tempBox[1]);

  var rotation = getRotation();
  var translation = getTranslation();
  subprogramState.incrementalSubprogram = undefined;

  for (var i = 0; i < numberOfSections; ++i) {
    var section = getSection(i);
    if (section.getId() != sectionId) {
      defineWorkPlane(section, false);

      // check for valid pattern
      if (subprogramType == SUB_PATTERN) {
        if (section.getPatternId() == subprogramId) {
          // CUSTOM: reuse multi-WCS subprograms - bypass the world-frame box
          // checks (which fail for rotary-tombstone WCS clones) and accept the
          // section as a valid incremental pattern clone. The subprogram body
          // is emitted in G91 so each CALL works regardless of starting frame.
          // Probing operations are excluded: their macro calls bake the work
          // offset (PS=<probeWorkOffset>) into the subprogram body, which is
          // only correct for one WCS.
          if (getProperty("reuseMultiWCSSubprograms")) {
            if (section.isMultiAxis() || isTCPSupportedByOperation(section) ||
                _section.getTool().type == TOOL_PROBE) {
              validSubprogram = false;
              break;
            }
            subprogramState.incrementalSubprogram = true;
            continue;
          }
          var patternPosition = new Array();
          patternPosition[0] = getFramePosition(section.getInitialPosition());
          patternPosition[1] = getFramePosition(section.getFinalPosition());
          tempBox = section.getBoundingBox();
          var patternBox = new Array();
          patternBox[0] = getFramePosition(tempBox[0]);
          patternBox[1] = getFramePosition(tempBox[1]);

          if (areSpatialBoxesSame(masterPosition, patternPosition) && areSpatialBoxesSame(masterBox, patternBox) && !section.isMultiAxis()) {
            subprogramState.incrementalSubprogram = subprogramState.incrementalSubprogram ? subprogramState.incrementalSubprogram : false;
          } else if (!areSpatialBoxesTranslated(masterPosition, patternPosition) || !areSpatialBoxesTranslated(masterBox, patternBox) || section.isMultiAxis() || isTCPSupportedByOperation(section)) {
            validSubprogram = false;
            break;
          } else {
            subprogramState.incrementalSubprogram = true;
          }
        }

      // check for valid cycle operation
      } else if (subprogramType == SUB_CYCLE) {
        if ((section.getNumberOfCyclePoints() == subprogramId) && (section.getNumberOfCycles() == 1)) {
          var patternInitial = getFramePosition(section.getInitialPosition());
          var patternFinal = getFramePosition(section.getFinalPosition());
          if (!areSpatialVectorsDifferent(patternInitial, masterPosition[0]) && !areSpatialVectorsDifferent(patternFinal, masterPosition[1])) {
            validSubprogram = true;
            break;
          }
        }
      }
    }
  }
  setRotation(rotation);
  setTranslation(translation);
  return (validSubprogram);
}

/**
 * Sets xyz and abc output formats to incremental or absolute type
 * @param {boolean} incremental true: Sets incremental mode, false: Sets absolute mode
 * @param {Vector} xyz Linear axis values for formating
 * @param {Vector} abc Rotary axis values for formating
*/
function setAbsIncMode(incremental, xyz, abc) {
  var outputFormats = [xOutput, yOutput, zOutput, aOutput, bOutput, cOutput];
  for (var i = 0; i < outputFormats.length; ++i) {
    outputFormats[i].setType(incremental ? TYPE_INCREMENTAL : TYPE_ABSOLUTE);
    if (typeof incPrefix != "undefined" && typeof absPrefix != "undefined") {
      outputFormats[i].setPrefix(incremental ? incPrefix[i] : absPrefix[i]);
    }
    if (i <= 2) { // xyz
      outputFormats[i].setCurrent(xyz.getCoordinate(i));
    } else { // abc
      outputFormats[i].setCurrent(abc.getCoordinate(i - 3));
    }
  }
  subprogramState.incrementalMode = incremental;
  if (typeof gAbsIncModal != "undefined") {
    if (incremental) {
      forceModals(gAbsIncModal);
    }
    writeBlock(gAbsIncModal.format(incremental ? 91 : 90));
  }
}

function setCyclePosition(_position) {
  var _spindleAxis;
  if (typeof gPlaneModal != "undefined") {
    _spindleAxis = gPlaneModal.getCurrent() == 17 ? Z : (gPlaneModal.getCurrent() == 18 ? Y : X);
  } else {
    var _spindleDirection = machineConfiguration.getSpindleAxis().getAbsolute();
    _spindleAxis = isSameDirection(_spindleDirection, new Vector(0, 0, 1)) ? Z : isSameDirection(_spindleDirection, new Vector(0, 1, 0)) ? Y : X;
  }
  switch (_spindleAxis) {
  case Z:
    zOutput.format(_position);
    break;
  case Y:
    yOutput.format(_position);
    break;
  case X:
    xOutput.format(_position);
    break;
  }
}

/**
 * Place cycle operation in subprogram
 * @param {Vector} initialPosition Initial position
 * @param {Vector} abc Machine axis angles
 * @param {boolean} incremental If the subprogram needs to go incremental mode
 */
function handleCycleSubprogram(initialPosition, abc, incremental) {
  subprogramState.cycleSubprogramIsActive &= !(cycleExpanded || isProbeOperation());
  if (subprogramState.cycleSubprogramIsActive) {
    // call subprogram
    subprogramCall();
    subprogramStart(initialPosition, abc, incremental);
  }
}

function writeSubprograms() {
  if (subprogramState.subprograms.length > 0) {
    writeln("");
    write(subprogramState.subprograms);
  }
}
// <<<<< INCLUDED FROM include_files/subprograms.cpi

// >>>>> INCLUDED FROM include_files/onRapid_fanuc.cpi
function onRapid(_x, _y, _z) {
  var x = xOutput.format(_x);
  var y = yOutput.format(_y);
  var z = zOutput.format(_z);
  if (x || y || z) {
    if (pendingRadiusCompensation >= 0) {
      error(localize("Radius compensation mode cannot be changed at rapid traversal."));
      return;
    }
    writeBlock(gMotionModal.format(G.RAPID), x, y, z);
    forceFeed();
  }
}
// <<<<< INCLUDED FROM include_files/onRapid_fanuc.cpi
// >>>>> INCLUDED FROM include_files/rewind.cpi
function onMoveToSafeRetractPosition() {
  if (!getSetting("allowCancelTCPBeforeRetracting", false)) {
    writeRetract(Z);
  }
  if (state.tcpIsActive) { // cancel TCP so that tool doesn't follow rotaries
    if (typeof setTCP == "function") {
      setTCP(false);
    } else {
      disableLengthCompensation(false);
    }
  }
  writeRetract(Z);
  if (getSetting("retract.homeXY.onIndexing", false)) {
    writeRetract(settings.retract.homeXY.onIndexing);
  }
}

/** Rotate axes to new position above reentry position */
function onRotateAxes(_x, _y, _z, _a, _b, _c) {
  // position rotary axes
  xOutput.disable();
  yOutput.disable();
  zOutput.disable();
  if (typeof unwindABC == "function") {
    unwindABC(new Vector(_a, _b, _c), false);
  }
  onRapid5D(_x, _y, _z, _a, _b, _c);
  setCurrentABC(new Vector(_a, _b, _c));
  machineSimulation({a:_a, b:_b, c:_c, coordinates:MACHINE});
  xOutput.enable();
  yOutput.enable();
  zOutput.enable();
  forceXYZ();
}

/** Return from safe position after indexing rotaries. */
function onReturnFromSafeRetractPosition(_x, _y, _z) {
  if (!machineConfiguration.isHeadConfiguration()) {
    writeInitialPositioning(new Vector(_x, _y, _z), true);
    if (highFeedMapping != HIGH_FEED_NO_MAPPING) {
      onLinear5D(_x, _y, _z, getCurrentDirection().x, getCurrentDirection().y, getCurrentDirection().z, highFeedrate);
    } else {
      onRapid5D(_x, _y, _z, getCurrentDirection().x, getCurrentDirection().y, getCurrentDirection().z);
    }
    machineSimulation({x:_x, y:_y, z:_z, a:getCurrentDirection().x, b:getCurrentDirection().y, c:getCurrentDirection().z});
  } else {
    if (tcp.isSupportedByOperation) {
      if (typeof setTCP == "function") {
        setTCP(true);
      } else {
        writeBlock(getOffsetCode(), hFormat.format(tool.lengthOffset));
      }
    }
    forceXYZ();
    xOutput.reset();
    yOutput.reset();
    zOutput.disable();
    if (highFeedMapping != HIGH_FEED_NO_MAPPING) {
      onLinear(_x, _y, _z, highFeedrate);
    } else {
      onRapid(_x, _y, _z);
    }
    machineSimulation({x:_x, y:_y});
    zOutput.enable();
    invokeOnRapid(_x, _y, _z);
  }
}
// <<<<< INCLUDED FROM include_files/rewind.cpi
// >>>>> INCLUDED FROM include_files/setProbeAngleMethod.cpi
function setProbeAngleMethod() {
  var axisRotIsSupported = false;
  var axes = [machineConfiguration.getAxisU(), machineConfiguration.getAxisV(), machineConfiguration.getAxisW()];
  for (var i = 0; i < axes.length; ++i) {
    if (axes[i].isEnabled() && isSameDirection((axes[i].getAxis()).getAbsolute(), new Vector(0, 0, 1)) && axes[i].isTable()) {
      axisRotIsSupported = true;
      if (settings.probing.probeAngleVariables.method == 0) { // Fanuc
        validate(i < 2, localize("Rotary table axis is invalid."));
        probeVariables.rotaryTableAxis = i;
      } else { // Haas
        probeVariables.rotaryTableAxis = axes[i].getCoordinate();
      }
      break;
    }
  }
  if (settings.probing.probeAngleMethod == undefined) {
    probeVariables.probeAngleMethod = axisRotIsSupported ? "AXIS_ROT" : getProperty("useG54x4") ? "G54.4" : "G68"; // automatic selection
  } else {
    probeVariables.probeAngleMethod = settings.probing.probeAngleMethod; // use probeAngleMethod from settings
    if (probeVariables.probeAngleMethod == "AXIS_ROT" && !axisRotIsSupported) {
      error(localize("Setting probeAngleMethod 'AXIS_ROT' is not supported on this machine."));
    }
  }
  probeVariables.outputRotationCodes = true;
}
// <<<<< INCLUDED FROM include_files/setProbeAngleMethod.cpi
