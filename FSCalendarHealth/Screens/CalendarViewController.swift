import FSCalendar
import UIKit

final class CalendarViewController: UIViewController {

    private let stepData: SimulatedStepData
    private var store: StepStore
    private let calendarView = FSCalendar()
    private let noticeLabel = UILabel()

    /// FSCalendar uses the device's time zone, so `calendar` should too.
    init(calendar: Calendar) {
        stepData = SimulatedStepData(calendar: calendar)
        store = stepData.makeStore()
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Daily Steps"
        view.backgroundColor = .systemBackground
        setUpSyncButton()
        setUpNoticeLabel()
        setUpCalendar()
        layOutViews()
    }

    private func setUpSyncButton() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: "Sync late data",
            primaryAction: UIAction { [weak self] _ in self?.syncLateData() }
        )
    }

    /// Delivers the same late batch on every tap. Only the first delivery changes the total.
    private func syncLateData() {
        store.add(stepData.lateBatch)
        calendarView.reloadData()
    }

    private func setUpNoticeLabel() {
        noticeLabel.text = "Simulated data"
        noticeLabel.font = .preferredFont(forTextStyle: .footnote)
        noticeLabel.textColor = .secondaryLabel
        noticeLabel.textAlignment = .center
    }

    private func setUpCalendar() {
        calendarView.dataSource = self
        calendarView.delegate = self
        calendarView.placeholderType = .none
        calendarView.appearance.titleDefaultColor = .label
        calendarView.appearance.subtitleDefaultColor = .secondaryLabel
        calendarView.setCurrentPage(stepData.firstDay, animated: false)
    }

    private func layOutViews() {
        [noticeLabel, calendarView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }
        let safeArea = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            noticeLabel.topAnchor.constraint(equalTo: safeArea.topAnchor, constant: 8),
            noticeLabel.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 16),
            noticeLabel.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -16),

            calendarView.topAnchor.constraint(equalTo: noticeLabel.bottomAnchor, constant: 8),
            calendarView.leadingAnchor.constraint(equalTo: safeArea.leadingAnchor, constant: 8),
            calendarView.trailingAnchor.constraint(equalTo: safeArea.trailingAnchor, constant: -8),
            calendarView.heightAnchor.constraint(equalToConstant: 420)
        ])
    }
}

extension CalendarViewController: FSCalendarDataSource {

    func calendar(_ calendar: FSCalendar, subtitleFor date: Date) -> String? {
        switch store.entry(on: date) {
        case .outsideRange: nil
        case .missing: "–"
        case .steps(let count): count.formatted()
        }
    }
}

extension CalendarViewController: FSCalendarDelegateAppearance {

    /// Makes the "no data" dash fainter than a recorded count. A recorded 0 looks like any other count.
    func calendar(
        _ calendar: FSCalendar,
        appearance: FSCalendarAppearance,
        subtitleDefaultColorFor date: Date
    ) -> UIColor? {
        store.entry(on: date) == .missing ? .tertiaryLabel : .secondaryLabel
    }
}
