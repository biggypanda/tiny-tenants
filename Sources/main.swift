import AppKit

MainActor.assumeIsolated {
    let args = CommandLine.arguments
    if args.count >= 3 && args[1] == "--sheet" { Export.sheet(args[2]); exit(0) }
    if args.count >= 3 && args[1] == "--iconset" { Export.iconset(args[2]); exit(0) }
    if args.count >= 3 && args[1] == "--shots" { Export.shots(args[2]); exit(0) }

    let app = NSApplication.shared
    let delegate = AppDelegate()
    app.delegate = delegate
    app.setActivationPolicy(.accessory)
    app.run()
}
