/// What one upload of readings changed in the store.
struct UploadResult: Equatable {
    /// The readings that were new. Only these add steps.
    let added: [StepReading]
    /// How many readings were already stored. They are ignored, so each reading counts once.
    let repeatCount: Int
}
