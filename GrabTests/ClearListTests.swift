import Testing
@testable import Grab

/// Clear List removes the downloads that are done (`isDone`) and keeps the ones that can still go on.
@MainActor
struct ClearListTests {
    @Test(arguments: [DownloadItem.State.finished, .failed, .cancelled])
    func clearsDoneDownloads(state: DownloadItem.State) {
        #expect(item(state).isDone)
    }

    @Test(arguments: [DownloadItem.State.queued, .starting, .downloading, .processing, .paused])
    func keepsRunningAndPausedDownloads(state: DownloadItem.State) {
        #expect(!item(state).isDone)
    }

    private func item(_ state: DownloadItem.State) -> DownloadItem {
        let item = DownloadItem(url: "https://example.com/video", options: DownloadOptions(), folder: "/tmp")
        item.state = state
        return item
    }
}
