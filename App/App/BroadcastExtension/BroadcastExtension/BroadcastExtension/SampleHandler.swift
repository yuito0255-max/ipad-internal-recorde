import ReplayKit
import AVFoundation

class SampleHandler: RPBroadcastSampleHandler {
    private var assetWriter: AVAssetWriter?
    private var audioInput: AVAssetWriterInput?
    private var isSessionStarted = false

    override func broadcastStarted(withSetupInfo setupInfo: [String : NSObject]?) {
        guard let containerURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: "group.com.yuito0255.InternalRecorder"
        ) else { return }

        let outputURL = containerURL.appendingPathComponent("record_\(Int(Date().timeIntervalSince1970)).m4a")

        do {
            let writer = try AVAssetWriter(outputURL: outputURL, fileType: .m4a)
            let settings: [String: Any] = [
                AVFormatIDKey: kAudioFormatMPEG4AAC,
                AVSampleRateKey: 44100,
                AVNumberOfChannelsKey: 2,
                AVEncoderBitRateKey: 128000
            ]
            let input = AVAssetWriterInput(mediaType: .audio, outputSettings: settings)
            input.expectsMediaDataInRealTime = true

            if writer.canAdd(input) {
                writer.add(input)
            }
            writer.startWriting()

            self.assetWriter = writer
            self.audioInput = input
        } catch {
            finishBroadcastWithError(error)
        }
    }

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer, with sampleBufferType: RPSampleBufferType) {
        guard sampleBufferType == .audioApp,
              let writer = assetWriter,
              let input = audioInput,
              CMSampleBufferDataIsReady(sampleBuffer) else { return }

        if !isSessionStarted {
            let startTime = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)
            writer.startSession(atSourceTime: startTime)
            isSessionStarted = true
        }

        if input.isReadyForMoreMediaData {
            input.append(sampleBuffer)
        }
    }

    override func broadcastFinished() {
        audioInput?.markAsFinished()
        assetWriter?.finishWriting {
            self.assetWriter = nil
            self.audioInput = nil
            self.isSessionStarted = false
        }
    }
}
