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

    /// TEMP-M1：护眼行各控件的命中矩阵（chip / 更多 / 按钮）。
    func testEyeRowControlMatrix() {
        openPopup()
        Thread.sleep(forTimeInterval: 1.0)
        let eyeChip = app.buttons["wakey.eyecare.interval.1200"]
        let eyeChip1h = app.buttons["wakey.eyecare.interval.3600"]
        let stretchChip = app.buttons["wakey.stretch.interval.1800"]
        print("M1 eyeChip frame=\(eyeChip.frame) hittable=\(eyeChip.isHittable)")
        print("M1 eyeChip1h frame=\(eyeChip1h.frame) hittable=\(eyeChip1h.isHittable)")
        print("M1 stretchChip frame=\(stretchChip.frame) hittable=\(stretchChip.isHittable)")
        if let eye = toggle(anchoredByChip: "wakey.eyecare.interval.1200") {
            print("M1 eyeToggle label=\(eye.label) frame=\(eye.element.frame) hittable=\(eye.element.isHittable)")
        }
        if let stretch = toggle(anchoredByChip: "wakey.stretch.interval.1800") {
            print("M1 stretchToggle label=\(stretch.label) frame=\(stretch.element.frame) hittable=\(stretch.element.isHittable)")
        }
        let shot = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        shot.name = "m1-popup"
        shot.lifetime = .keepAlways
        add(shot)

        // 1) 点击护眼「1小时」chip，看选中态是否变化（选中态决定该 chip 是否高亮）。
        eyeChip1h.click()
        Thread.sleep(forTimeInterval: 0.8)
        if let eye = toggle(anchoredByChip: "wakey.eyecare.interval.1200") {
            print("M1 after chip1h click eyeToggle=\(eye.label)")
        }
        print("M1 chip1h selected=\(eyeChip1h.isSelected) chip1200 selected=\(eyeChip.isSelected)")

        // 2) 点击护眼按钮。
        if let eye = toggle(anchoredByChip: "wakey.eyecare.interval.1200") {
            eye.element.click()
        }
        Thread.sleep(forTimeInterval: 1.0)
        print("M1 after eye button click eyeToggle=\(toggle(anchoredByChip: "wakey.eyecare.interval.1200")?.label ?? "?")")
        print("M1 chip1h selected after button=\(eyeChip1h.isSelected)")

        // 3) 点击拉伸按钮对照。
        if let stretch = toggle(anchoredByChip: "wakey.stretch.interval.1800") {
            stretch.element.click()
        }
        Thread.sleep(forTimeInterval: 1.0)
        print("M1 after stretch button click stretchToggle=\(toggle(anchoredByChip: "wakey.stretch.interval.1800")?.label ?? "?")")
    }

    /// TEMP-D1：弹窗稳定后直接点击护眼按钮，记录行几何与滚动状态。
    func testEyeRowStabledClickDiagnosis() {
        openPopup()
        Thread.sleep(forTimeInterval: 2.5)
        dumpRowGeometry(tag: "D1 settled")
        if let eye = toggle(anchoredByChip: "wakey.eyecare.interval.1200") {
            print("D1 eyeToggle label=\(eye.label) frame=\(eye.element.frame) hittable=\(eye.element.isHittable)")
            eye.element.click()
        }
        Thread.sleep(forTimeInterval: 1.2)
        print("D1 after eye click label=\(toggle(anchoredByChip: "wakey.eyecare.interval.1200")?.label ?? "?")")
        if let stretch = toggle(anchoredByChip: "wakey.stretch.interval.1800") {
            stretch.element.click()
        }
        Thread.sleep(forTimeInterval: 1.0)
        print("D1 after stretch click label=\(toggle(anchoredByChip: "wakey.stretch.interval.1800")?.label ?? "?")")
        dumpRowGeometry(tag: "D1 after clicks")
    }

    /// TEMP-D2：先悬停设备内存行（触发 hover 详情浮层），再点击护眼按钮。
    func testEyeRowAfterHoverDiagnosis() {
        openPopup()
        Thread.sleep(forTimeInterval: 2.0)
        let mem = app.staticTexts["内存"].firstMatch
        if mem.exists {
            mem.hover()
            print("D2 hovered memory row frame=\(mem.frame)")
            Thread.sleep(forTimeInterval: 1.5)
        } else {
            print("D2 memory static text not found")
        }
        if let eye = toggle(anchoredByChip: "wakey.eyecare.interval.1200") {
            print("D2 eyeToggle label=\(eye.label) frame=\(eye.element.frame) hittable=\(eye.element.isHittable)")
            eye.element.click()
        }
        Thread.sleep(forTimeInterval: 1.2)
        print("D2 after eye click label=\(toggle(anchoredByChip: "wakey.eyecare.interval.1200")?.label ?? "?")")
    }

    /// TEMP-R1：第二次打开弹窗后点击护眼「开始」，检验首开多趟布局是否是根因。
    func testEyeStartSecondOpenDiagnosis() {
        openPopup()
        Thread.sleep(forTimeInterval: 1.5)
        statusBarButton.click()
        Thread.sleep(forTimeInterval: 1.0)
        openPopup()
        Thread.sleep(forTimeInterval: 1.5)
        guard let eye = toggle(anchoredByChip: "wakey.eyecare.interval.1200") else {
            print("R1 second open: no toggle")
            return
        }
        print("R1 second open label=\(eye.label)")
        eye.element.click()
        let after = waitForLabelChange(anchoredByChip: "wakey.eyecare.interval.1200", from: "开始", timeout: 2)
        print("R1 second open after click=\(after)")
        if after != "停止", let retry = toggle(anchoredByChip: "wakey.eyecare.interval.1200") {
            retry.element.click()
            let second = waitForLabelChange(anchoredByChip: "wakey.eyecare.interval.1200", from: "开始", timeout: 2)
            print("R1 second open retry=\(second)")
        }
    }

    /// TEMP-R2：先微滚动滚动区，再点击护眼「开始」，检验滚动是否刷新命中图。
    func testEyeStartAfterScrollDiagnosis() {
        openPopup()
        Thread.sleep(forTimeInterval: 1.5)
        let scrolls = app.scrollViews.allElementsBoundByIndex
        for (i, sv) in scrolls.enumerated() { print("R2 scroll[\(i)] frame=\(sv.frame)") }
        guard let scroll = scrolls.first(where: { $0.frame.minX > 600 && $0.frame.width <= 340 }) else {
            print("R2 popup scrollview not found")
            return
        }
        print("R2 picked scroll frame=\(scroll.frame)")
        let start = scroll.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.6))
        let end = scroll.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.55))
        start.press(forDuration: 0.05, thenDragTo: end)
        Thread.sleep(forTimeInterval: 1.0)
        guard let eye = toggle(anchoredByChip: "wakey.eyecare.interval.1200") else {
            print("R2 no toggle after scroll")
            return
        }
        print("R2 after scroll label=\(eye.label)")
        eye.element.click()
        let after = waitForLabelChange(anchoredByChip: "wakey.eyecare.interval.1200", from: "开始", timeout: 2)
        print("R2 after click=\(after)")
    }

    /// TEMP-R4：先悬停护眼按钮本身，再点击，检验按行悬停是否刷新命中区域。
    func testEyeStartAfterHoverEyeDiagnosis() {
        openPopup()
        Thread.sleep(forTimeInterval: 1.5)
        guard let eye = toggle(anchoredByChip: "wakey.eyecare.interval.1200") else {
            print("R4 no toggle")
            return
        }
        eye.element.hover()
        Thread.sleep(forTimeInterval: 0.8)
        eye.element.click()
        let after = waitForLabelChange(anchoredByChip: "wakey.eyecare.interval.1200", from: "开始", timeout: 2)
        print("R4 after hover+click=\(after)")
    }

    /// TEMP-D3：在标题区（无按钮的 x）沿纵向阶梯点击，记录每个点击被哪一行消费，
    /// 用 (screenY - localY) 反推该行命中区的实际顶部。
    func testEyeRowStaircaseDiagnosis() {
        openPopup()
        Thread.sleep(forTimeInterval: 1.5)
        let mem = app.staticTexts["内存"].firstMatch
        let chip = app.buttons["wakey.eyecare.interval.1200"]
        let eye = toggle(anchoredByChip: "wakey.eyecare.interval.1200")!.element
        let top = mem.frame.minY - 10
        let bottom = eye.frame.maxY + 40
        print("D3 memFrame=\(mem.frame) eyeFrame=\(eye.frame) chipFrame=\(chip.frame) scan=\(top)...\(bottom)")
        let anchor = chip.coordinate(withNormalizedOffset: .zero)
        var y = top
        while y <= bottom {
            let point = anchor.withOffset(CGVector(dx: 700 - chip.frame.minX, dy: y - chip.frame.minY))
            point.click()
            Thread.sleep(forTimeInterval: 0.35)
            y += 10
        }
        print("D3 done")
    }

    private func dumpRowGeometry(tag: String) {
        for chip in [
            "wakey.eyecare.interval.1200",
            "wakey.stretch.interval.1800",
            "wakey.hydration.interval.7200",
        ] {
            let el = app.buttons[chip]
            if el.exists, let t = toggle(anchoredByChip: chip) {
                print("\(tag) chip=\(chip) chipFrame=\(el.frame) toggle=\(t.label) frame=\(t.element.frame)")
            } else {
                print("\(tag) chip=\(chip) chipExists=\(el.exists) toggle=nil")
            }
        }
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

    /// 冻结用户截图状态：护眼=开始，活动/补水=停止（运行中）。
    func testSeedMatchesUserScreenshotState() {
        deactivateWakey()
        openPopup()
        Thread.sleep(forTimeInterval: 1.0)
        XCTAssertEqual(toggle(anchoredByChip: "wakey.eyecare.interval.1200")?.label, "开始", "护眼应为未运行")
        XCTAssertEqual(toggle(anchoredByChip: "wakey.stretch.interval.1800")?.label, "停止", "活动应为运行中")
        let hydrationChip = app.buttons["wakey.hydration.interval.7200"]
        XCTAssertTrue(hydrationChip.exists, "补水 chip 未出现")
        let hydrationToggle = toggleQuery.allElementsBoundByIndex
            .filter { abs($0.frame.midY - hydrationChip.frame.midY) < 12 }
            .first
        XCTAssertEqual(hydrationToggle?.label, "停止", "补水应为运行中")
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
