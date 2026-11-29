import Foundation

/// Executes the original Beacon Rescue program's 8086 and DOS service subset.
public struct DOSSession {
    public enum Status: Equatable {
        case awaitingKey
        case exited(UInt8)
    }

    public enum RuntimeError: Error, Equatable {
        case invalidProgramSize
        case instructionOutsideProgram
        case unsupportedOpcode(UInt8)
        case unsupportedInterrupt(UInt8)
        case unsupportedDOSService(UInt8)
        case invalidText
        case instructionLimit
        case outputLimit
    }

    public private(set) var status = Status.awaitingKey

    public var transcript: String {
        String(decoding: screen, as: UTF8.self)
    }

    private static let loadAddress = 0x0100
    private static let maximumProgramSize = 0xFF00
    private static let instructionsPerInput = 4096
    private static let maximumOutputBytes = 16 * 1024

    private let program: [UInt8]
    private var instructionPointer = 0
    private var ax: UInt16 = 0
    private var dx: UInt16 = 0
    private var zeroFlag = false
    private var screen: [UInt8] = []

    private var al: UInt8 {
        get { UInt8(truncatingIfNeeded: ax) }
        set { ax = (ax & 0xFF00) | UInt16(newValue) }
    }

    private var ah: UInt8 {
        get { UInt8(ax >> 8) }
        set { ax = (UInt16(newValue) << 8) | (ax & 0x00FF) }
    }

    public init(program: Data) throws {
        guard (1...Self.maximumProgramSize).contains(program.count) else {
            throw RuntimeError.invalidProgramSize
        }
        self.program = Array(program)
        try executeUntilBlocked()
    }

    public mutating func press(_ key: UInt8) throws {
        guard status == .awaitingKey else { return }
        al = key
        try executeUntilBlocked()
    }

    private mutating func executeUntilBlocked() throws {
        for _ in 0..<Self.instructionsPerInput {
            let opcode = try readByte()
            switch opcode {
            case 0xB0: // MOV AL, imm8
                al = try readByte()
            case 0xB4: // MOV AH, imm8
                ah = try readByte()
            case 0xB8: // MOV AX, imm16
                ax = try readWord()
            case 0xBA: // MOV DX, imm16
                dx = try readWord()
            case 0x3C: // CMP AL, imm8
                zeroFlag = try al == readByte()
            case 0x74, 0x75, 0xEB: // JE, JNE, JMP (short)
                let displacement = Int(Int8(bitPattern: try readByte()))
                if opcode == 0xEB || (opcode == 0x74) == zeroFlag {
                    instructionPointer += displacement
                }
            case 0xCD: // INT imm8
                let interrupt = try readByte()
                guard interrupt == 0x21 else {
                    throw RuntimeError.unsupportedInterrupt(interrupt)
                }
                switch ah {
                case 0x08:
                    status = .awaitingKey
                    return
                case 0x09:
                    try printDOSString()
                    al = 0x24
                case 0x4C:
                    status = .exited(al)
                    return
                default:
                    throw RuntimeError.unsupportedDOSService(ah)
                }
            default:
                throw RuntimeError.unsupportedOpcode(opcode)
            }
        }
        throw RuntimeError.instructionLimit
    }

    private mutating func readByte() throws -> UInt8 {
        guard program.indices.contains(instructionPointer) else {
            throw RuntimeError.instructionOutsideProgram
        }
        defer { instructionPointer += 1 }
        return program[instructionPointer]
    }

    private mutating func readWord() throws -> UInt16 {
        let low = UInt16(try readByte())
        let high = UInt16(try readByte())
        return low | (high << 8)
    }

    private mutating func printDOSString() throws {
        let start = Int(dx) - Self.loadAddress
        guard program.indices.contains(start),
              let end = program[start...].firstIndex(of: 0x24) else {
            throw RuntimeError.invalidText
        }
        let text = program[start..<end]
        guard text.allSatisfy({ $0 == 9 || $0 == 10 || $0 == 13 || (32...126).contains($0) }) else {
            throw RuntimeError.invalidText
        }
        let printable = text.filter { $0 != 13 }
        guard printable.count <= Self.maximumOutputBytes - screen.count else {
            throw RuntimeError.outputLimit
        }
        screen.append(contentsOf: printable)
    }
}
