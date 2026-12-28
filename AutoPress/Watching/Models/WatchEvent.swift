enum WatchEvent: Equatable {

    case permissionMissing
    case applicationNotRunning
    case searching
    case scanIncomplete
    case pressed(label: String)
    case pressFailed(label: String)
}
