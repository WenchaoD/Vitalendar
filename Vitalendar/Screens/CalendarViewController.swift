import FSCalendar
import UIKit

/// The main screen: the month, the selected day, and the button that sends the late upload.
final class CalendarViewController: UIViewController {

    private let stepData: SimulatedStepData
    private var store: StepStore
    private var summary: StepSummary
    /// Oldest first.
    private var uploads: [UploadText]

    private let calendarView = FSCalendar()
    private lazy var monthCard = MonthCard(calendarView: calendarView)
    private let dayCard = DayCard()
    private lazy var scrollView = CardScrollView([monthCard, dayCard])
    private let syncBar = SyncBar()
    private lazy var calendarHeight = calendarView.heightAnchor.constraint(equalToConstant: Self.sixRowHeight)

    /// FSCalendar divides its first height into six rows. It then asks for less when a month has fewer.
    private static let sixRowHeight = weekdayHeight + 6 * 65 + 10
    private static let weekdayHeight: CGFloat = 22

    /// FSCalendar uses the device's time zone, so `calendar` should too.
    init(calendar: Calendar) {
        stepData = SimulatedStepData(calendar: calendar)
        store = stepData.makeStore()
        summary = store.summary()
        uploads = [UploadText(UploadResult(added: stepData.readings, repeatCount: 0), in: store)]
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = Theme.background
        setUpNavigationBar()
        setUpCalendar()
        setUpActions()
        layOutViews()
        showMonth()
        // The late upload is for this day, so the screen opens on the gap that it fills.
        select(stepData.lateBatch[0].measuredAt)
        syncBar.show(uploads[0])
        registerForTraitChanges(
            [UITraitPreferredContentSizeCategory.self]
        ) { (controller: CalendarViewController, _: UITraitCollection) in
            controller.updateCalendarFonts()
            controller.calendarView.reloadData()
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        // Lets the last card scroll clear of the bar that covers it.
        let coveredHeight = view.safeAreaLayoutGuide.layoutFrame.maxY - syncBar.frame.minY + SyncBar.topPadding
        scrollView.contentInset.bottom = coveredHeight + 4
        scrollView.verticalScrollIndicatorInsets.bottom = coveredHeight
    }

    // MARK: - Setup

    private func setUpNavigationBar() {
        title = "Daily Steps"
        navigationController?.navigationBar.prefersLargeTitles = true
        navigationItem.largeTitleDisplayMode = .inline
        let item = UIBarButtonItem(
            title: "Simulated data",
            primaryAction: UIAction { [weak self] _ in self?.showAboutData() }
        )
        item.accessibilityHint = "Explains the data and the marks"
        navigationItem.rightBarButtonItem = item
    }

    private func setUpCalendar() {
        calendarView.dataSource = self
        calendarView.delegate = self
        calendarView.register(DayCell.self, forCellReuseIdentifier: DayCell.reuseIdentifier)
        calendarView.today = nil
        calendarView.placeholderType = .none
        calendarView.adjustsBoundingRectWhenChangingMonths = true
        calendarView.headerHeight = 0
        calendarView.calendarHeaderView.isHidden = true
        calendarView.weekdayHeight = Self.weekdayHeight
        calendarView.appearance.weekdayTextColor = Theme.secondaryText
        updateCalendarFonts()
        calendarView.setCurrentPage(stepData.firstDay, animated: false)
    }

    /// FSCalendar sets these fonts itself, so they do not follow the text size on their own.
    private func updateCalendarFonts() {
        calendarView.appearance.weekdayFont = Theme.font(11, .semibold, maximum: 13)
        calendarView.appearance.titleFont = Theme.numberFont(12.5, .semibold, maximum: 15)
    }

    private func setUpActions() {
        monthCard.previousButton.addAction(UIAction { [weak self] _ in self?.turnPage(by: -1) }, for: .touchUpInside)
        monthCard.nextButton.addAction(UIAction { [weak self] _ in self?.turnPage(by: 1) }, for: .touchUpInside)
        monthCard.returnButton.addAction(UIAction { [weak self] _ in self?.returnToData() }, for: .touchUpInside)
        syncBar.syncButton.addAction(UIAction { [weak self] _ in self?.syncLateData() }, for: .touchUpInside)
        syncBar.statusButton.addAction(UIAction { [weak self] _ in self?.showSyncHistory() }, for: .touchUpInside)
    }

    private func layOutViews() {
        view.addFilling(scrollView)
        syncBar.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(syncBar)
        let restingPosition = syncBar.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: 8)
        restingPosition.priority = .defaultHigh
        NSLayoutConstraint.activate([
            calendarHeight,
            syncBar.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            syncBar.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            restingPosition,
            syncBar.bottomAnchor.constraint(lessThanOrEqualTo: view.bottomAnchor, constant: -16)
        ])
    }

    // MARK: - Months

    private var firstPage: Date { stepData.calendar.date(byAdding: .month, value: -1, to: stepData.firstDay)! }
    private var lastPage: Date { stepData.calendar.date(byAdding: .month, value: 1, to: stepData.firstDay)! }
    private var dataMonth: String { name(ofMonth: stepData.firstDay) }

    private func name(ofMonth date: Date) -> String {
        date.formatted(stepData.calendar.dateFormat.month(.wide).year())
    }

    private func turnPage(by months: Int) {
        let page = stepData.calendar.date(byAdding: .month, value: months, to: calendarView.currentPage)!
        calendarView.setCurrentPage(page, animated: !UIAccessibility.isReduceMotionEnabled)
    }

    private func returnToData() {
        calendarView.setCurrentPage(stepData.firstDay, animated: !UIAccessibility.isReduceMotionEnabled)
    }

    /// Updates the text around the calendar for the month it shows.
    private func showMonth() {
        let page = calendarView.currentPage
        let isCovered = store.range.contains(page)
        if isCovered {
            monthCard.show(month: name(ofMonth: page), summary: summary)
        } else {
            monthCard.showNotCovered(month: name(ofMonth: page), coveredMonth: dataMonth)
        }
        dayCard.isHidden = !isCovered
        monthCard.previousButton.isEnabled = page > firstPage
        monthCard.nextButton.isEnabled = page < lastPage
    }

    // MARK: - Days

    private func select(_ date: Date) {
        calendarView.select(date, scrollToDate: true)
        showDay(date)
    }

    private func showDay(_ date: Date) {
        dayCard.show(DayText(date: date, in: store), isLate: store.daysLate(on: date) > 0)
    }

    // MARK: - Uploads

    /// Sends the same late upload on every tap. Only the first one changes the totals.
    private func syncLateData() {
        let result = store.add(stepData.lateBatch)
        let upload = UploadText(result, in: store)
        let day = stepData.lateBatch[0].measuredAt
        uploads.append(upload)
        summary = store.summary()

        calendarView.reloadData()
        select(day)
        showMonth()
        syncBar.show(upload)

        if !result.added.isEmpty {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            showChange(on: day)
        }
        UIAccessibility.post(notification: .announcement, argument: "\(upload.status). \(upload.statusDetail).")
    }

    private func showChange(on day: Date) {
        guard !UIAccessibility.isReduceMotionEnabled else { return }
        calendarView.layoutIfNeeded()
        (calendarView.cell(for: day, at: .current) as? DayCell)?.animateMark()
    }

    // MARK: - Sheets

    private func showSyncHistory() {
        present(SyncHistoryViewController(uploads: uploads, month: dataMonth), detents: [.medium(), .large()])
    }

    private func showAboutData() {
        present(AboutDataViewController(summary: summary, month: dataMonth), detents: [.large()])
    }

    private func present(_ sheet: SheetViewController, detents: [UISheetPresentationController.Detent]) {
        let navigationController = UINavigationController(rootViewController: sheet)
        navigationController.sheetPresentationController?.detents = detents
        navigationController.sheetPresentationController?.prefersGrabberVisible = true
        present(navigationController, animated: true)
    }
}

extension CalendarViewController: FSCalendarDataSource, FSCalendarDelegate {

    func minimumDate(for calendar: FSCalendar) -> Date {
        firstPage
    }

    func maximumDate(for calendar: FSCalendar) -> Date {
        stepData.calendar.dateInterval(of: .month, for: lastPage)!.end.addingTimeInterval(-1)
    }

    func calendar(_ calendar: FSCalendar, cellFor date: Date, at position: FSCalendarMonthPosition) -> FSCalendarCell {
        let cell = calendar.dequeueReusableCell(withIdentifier: DayCell.reuseIdentifier, for: date, at: position)
        let isLate = store.daysLate(on: date) > 0
        (cell as? DayCell)?.configure(
            with: DayText(date: date, in: store),
            mark: DayMark(store.entry(on: date), isLate: isLate, highestCount: summary.highestCount)
        )
        return cell
    }

    func calendar(_ calendar: FSCalendar, shouldSelect date: Date, at monthPosition: FSCalendarMonthPosition) -> Bool {
        store.entry(on: date) != .outsideRange
    }

    func calendar(_ calendar: FSCalendar, didSelect date: Date, at monthPosition: FSCalendarMonthPosition) {
        showDay(date)
    }

    func calendar(_ calendar: FSCalendar, boundingRectWillChange bounds: CGRect, animated: Bool) {
        calendarHeight.constant = bounds.height
        view.layoutIfNeeded()
    }

    func calendarCurrentPageDidChange(_ calendar: FSCalendar) {
        showMonth()
    }
}
