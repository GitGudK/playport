import Foundation
import Testing
@testable import PlayportCore

@Test func winsByCompletingAllThreeRounds() throws {
    var session = try DOSSession(program: BeaconFixture.program())
    #expect(session.status == .awaitingKey)
    #expect(session.transcript.contains("Which receiver do you try?"))
    try session.press(50)
    #expect(session.status == .awaitingKey)
    #expect(session.transcript.contains("lower frequency"))
    try session.press(49)
    #expect(session.status == .awaitingKey)
    #expect(session.transcript.contains("confirm channel two"))
    try session.press(50)
    #expect(session.status == .exited(0))
    #expect(session.transcript.contains("You win!"))
}

@Test func incorrectChoiceLosesTheGame() throws {
    var session = try DOSSession(program: BeaconFixture.program())
    try session.press(49)
    #expect(session.status == .exited(1))
    #expect(session.transcript.contains("battery ran out"))
}

@Test func rejectsNonTerminatingInstructions() {
    #expect(throws: DOSSession.RuntimeError.instructionLimit) {
        try DOSSession(program: Data([0xEB, 0xFE]))
    }
}

@Test func rejectsUnsupportedAndTruncatedPrograms() {
    #expect(throws: DOSSession.RuntimeError.unsupportedInterrupt(0x10)) {
        try DOSSession(program: Data([0xCD, 0x10]))
    }
    #expect(throws: DOSSession.RuntimeError.instructionOutsideProgram) {
        try DOSSession(program: Data([0xBA, 0x00]))
    }
}
