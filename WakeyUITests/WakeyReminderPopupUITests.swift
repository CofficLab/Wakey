import XCTest

/// 状态栏提醒弹窗：提醒行的「开始 / 停止」按钮交互回归测试。
///
/// 不用行标题定位（设置窗口侧边栏也有同名条目标题，会匹配错窗口），
/// 而是用每行独有的间隔 chip identifier 锚定行，再取同一行右侧的开关按钮。
final class WakeyReminderPopupUITests: WakeyUITestBase {
    override var launchLanguage: (language: String, locale: String)? {
        ("zh-Hans", "zh_CN")
    }

    /// 清空提醒插件的持久化运行状态，保证每次从「开始」态起步。
    override var extraLaunchArguments: [String] {
        ["-wakey-reset-reminder-state"]
    }

    func testEyeCareStartButtonResponds() {
        assertToggleWorks(anchoredByChip: "wakey.eyecare.interval.1200")
    }

    func testStretchStartButtonResponds() {
        assertToggleWorks(anchoredByChip: "wakey.stretch.interval.1800")
    }

    private func assertToggleWorks(
        anchoredByChip chipID: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        openPopup()
        guard let startToggle = toggle(anchoredByChip: chipID) else {
            XCTFail("未找到该提醒行的开始按钮", file: file, line: line)
            return
        }
        if startToggle.label == "停止" {
            startToggle.element.click()
            _ = waitForLabelChange(anchoredByChip: chipID, from: "停止")
        }
        guard let toggleToStart = toggle(anchoredByChip: chipID) else {
            XCTFail("收敛后未找到开始按钮", file: file, line: line)
            return
        }
        XCTAssertEqual(toggleToStart.label, "开始", "提醒应处于未运行状态", file: file, line: line)

        toggleToStart.element.click()
        let afterStart = waitForLabelChange(anchoredByChip: chipID, from: "开始")
        XCTAssertEqual(
            afterStart, "停止",
            "点击「开始」后按钮未变为「停止」。chip=\(chipID)", file: file, line: line
        )

        if let stopToggle = toggle(anchoredByChip: chipID), stopToggle.label == "停止" {
            stopToggle.element.click()
            _ = waitForLabelChange(anchoredByChip: chipID, from: "停止", timeout: 2)
        }
    }

    // MARK: - Helpers

    private func toggle(anchoredByChip chipID: String) -> (label: String, element: XCUIElement)? {
        let chip = app.buttons[chipID]
        guard chip.exists else { return nil }
        let chipFrame = chip.frame
        guard chipFrame.width > 0, chipFrame.height > 0 else { return nil }
        let candidates = toggleQuery.allElementsBoundByIndex
            .filter {
                abs($0.frame.midY - chipFrame.midY) < 12
                    && $0.frame.minX > chipFrame.maxX
            }
            .sorted { $0.frame.minX < $1.frame.minX }
        guard let best = candidates.first else { return nil }
        return (best.label, best)
    }

    private var toggleQuery: XCUIElementQuery {
        app.buttons.matching(
            NSPredicate(format: "label == %@ OR label == %@", "开始", "停止")
        )
    }

    private func waitForLabelChange(
        anchoredByChip chipID: String,
        from old: String,
        timeout: TimeInterval = 4
    ) -> String {
        let deadline = Date().addingTimeInterval(timeout)
        var latest = old
        while Date() < deadline {
            if let toggle = toggle(anchoredByChip: chipID) {
                latest = toggle.label
            }
            if latest != old { return latest }
            Thread.sleep(forTimeInterval: 0.15)
        }
        return latest
    }
}

/// 复现用户真实使用场景：应用不在前台（点开弹窗时 Wakey 未激活）。
///
/// 启动时预置用户截图里的状态：护眼未运行（显示「开始」）、活动与补水运行中。
/// 无设置窗口的启动方式会让 XCTest 对菜单栏应用的状态栏 AX 查询超时，
/// 因此仍打开设置窗口保证测试基础设施可用，再激活 Finder 让 Wakey 退到后台。
final class WakeyReminderPopupUserScenarioUITests: WakeyUITestBase {
    override var launchLanguage: (language: String, locale: String)? {
        ("zh-Hans", "zh_CN")
    }

    override var extraLaunchArguments: [String] {
        ["-wakey-seed-user-reminder-state"]
    }

    private func deactivateWakey() {
        XCUIApplication(bundleIdentifier: "com.apple.finder").activate()
        Thread.sleep(forTimeInterval: 0.8)
    }

    /// 弹窗打开后立即点击护眼「开始」——模拟用户打开弹窗马上点的操作节奏。
    func testEyeStartImmediateClickInactiveApp() {
        deactivateWakey()
        openPopup()
        guard let eye = toggle(anchoredByChip: "wakey.eyecare.interval.1200") else {
            XCTFail("未找到护眼开关")
            return
        }
        XCTAssertEqual(eye.label, "开始", "预置状态应为未运行")
        eye.element.click()
        let first = waitForLabelChange(anchoredByChip: "wakey.eyecare.interval.1200", from: "开始", timeout: 2)
        if first != "停止" {
            print("SCENARIO 首次点击未生效，再点一次验证是否仅丢首次点击")
            if let retry = toggle(anchoredByChip: "wakey.eyecare.interval.1200") {
                retry.element.click()
            }
            let second = waitForLabelChange(anchoredByChip: "wakey.eyecare.interval.1200", from: "开始", timeout: 2)
            XCTAssertEqual(second, "停止", "连续两次点击都无法启动护眼提醒")
        }
    }

    /// 等弹窗完全稳定后再点击——对标回归用例的操作节奏。
    func testEyeStartDelayedClickInactiveApp() {
        deactivateWakey()
        openPopup()
        Thread.sleep(forTimeInterval: 1.5)
        guard let eye = toggle(anchoredByChip: "wakey.eyecare.interval.1200") else {
            XCTFail("未找到护眼开关")
            return
        }
        XCTAssertEqual(eye.label, "开始", "预置状态应为未运行")
        eye.element.click()
        let after = waitForLabelChange(anchoredByChip: "wakey.eyecare.interval.1200", from: "开始")
        XCTAssertEqual(after, "停止", "点击护眼「开始」无反应")
    }

    /// 冻结用户截图状态：护眼=开始，活动=停止（运行中）。
    /// 补水行位于滚动区可视范围之外，AX 树不可见，这里不做断言。
    func testSeedMatchesUserScreenshotState() {
        deactivateWakey()
        openPopup()
        Thread.sleep(forTimeInterval: 1.0)
        XCTAssertEqual(toggle(anchoredByChip: "wakey.eyecare.interval.1200")?.label, "开始", "护眼应为未运行")
        XCTAssertEqual(toggle(anchoredByChip: "wakey.stretch.interval.1800")?.label, "停止", "活动应为运行中")
    }

    // MARK: - Helpers

    private func toggle(anchoredByChip chipID: String) -> (label: String, element: XCUIElement)? {
        let chip = app.buttons[chipID]
        guard chip.exists else { return nil }
        let chipFrame = chip.frame
        guard chipFrame.width > 0, chipFrame.height > 0 else { return nil }
        let candidates = toggleQuery.allElementsBoundByIndex
            .filter {
                abs($0.frame.midY - chipFrame.midY) < 12
                    && $0.frame.minX > chipFrame.maxX
            }
            .sorted { $0.frame.minX < $1.frame.minX }
        guard let best = candidates.first else { return nil }
        return (best.label, best)
    }

    private var toggleQuery: XCUIElementQuery {
        app.buttons.matching(
            NSPredicate(format: "label == %@ OR label == %@", "开始", "停止")
        )
    }

    private func waitForLabelChange(
        anchoredByChip chipID: String,
        from old: String,
        timeout: TimeInterval = 4
    ) -> String {
        let deadline = Date().addingTimeInterval(timeout)
        var latest = old
        while Date() < deadline {
            if let toggle = toggle(anchoredByChip: chipID) {
                latest = toggle.label
            }
            if latest != old { return latest }
            Thread.sleep(forTimeInterval: 0.15)
        }
        return latest
    }
}
