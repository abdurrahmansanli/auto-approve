import Combine

struct RunningWatcher {

    let watcher: ButtonWatcher
    let eventSubscription: AnyCancellable
}
