/* Wakey 界面模拟器 — renderWakey({ lang, platform, view })
   弹窗与移动端文案取自 Wakey 实际 xcstrings（en / zh-Hans / zh-Hant，与插件真实本地化一致）。 */
(() => {
  const PACKS = {
    hans: {
      caffeinate: "防休眠", eyecare: "护眼", stretch: "活动", hydration: "补水", settings: "设置…",
      duration: "时长", actions: "操作", status: "状态", interval: "提醒间隔",
      d30: "30 分钟", d1: "1 小时", d2: "2 小时", dIndef: "永久",
      mode1: "阻止休眠并保持屏幕常亮", mode2: "阻止休眠并允许屏幕关闭", inst: "阻止休眠并立即关闭屏幕",
      nextMins: (n) => `下次休息：${n} 分钟`, today: (n) => `今日：${n} 次休息`,
      offEyecare: "护眼提醒已关闭", start: "开始", stop: "停止",
      notes: {
        eyecare: "远离屏幕20秒，让眼睛休息一下。",
        stretch: "站起来活动一下身体吧。",
        hydration: "别忘了喝点水！",
      },
      i20: "20 分钟", i30: "30 分钟", i45: "45 分钟", i1: "1 小时", i2: "2 小时",
      tabs: ["护眼", "活动", "补水", "设置"],
      mbMenus: ["访达", "文件", "编辑", "显示", "前往", "窗口", "帮助"],
      pro: {
        badge: "PRO", title: "Wakey Pro", sub: "解锁全部高级功能，支持后续开发",
        lifetime: "买断", lifetimeDesc: "一次购买，永久使用", annual: "年付", annualDesc: "畅享全部更新",
        rec: "超值", priceLife: "¥18.00", priceAnnual: "¥6.00", unit: "/年",
        buy: "立即购买", restore: "恢复购买", privacy: "隐私政策", terms: "使用条款",
        tags: ["防休眠", "护眼", "活动", "补水", "未来新功能"],
      },
    },
    hant: {
      caffeinate: "防休眠", eyecare: "護眼", stretch: "活動", hydration: "補水", settings: "設定…",
      duration: "時長", actions: "操作", status: "狀態", interval: "提醒間隔",
      d30: "30 分鐘", d1: "1 小時", d2: "2 小時", dIndef: "永久",
      mode1: "阻止休眠並保持螢幕常亮", mode2: "阻止休眠並允許螢幕關閉", inst: "阻止休眠並立即關閉螢幕",
      nextMins: (n) => `下次休息：${n} 分鐘`, today: (n) => `今日：${n} 次休息`,
      offEyecare: "護眼提醒已關閉", start: "開始", stop: "停止",
      notes: {
        eyecare: "遠離螢幕20秒，讓眼睛休息一下。",
        stretch: "站起來活動一下身體吧。",
        hydration: "別忘記喝點水！",
      },
      i20: "20 分鐘", i30: "30 分鐘", i45: "45 分鐘", i1: "1 小時", i2: "2 小時",
      tabs: ["護眼", "活動", "補水", "設定"],
      mbMenus: ["訪達", "文件", "編輯", "顯示", "前往", "窗口", "幫助"],
      pro: {
        badge: "PRO", title: "Wakey Pro", sub: "解鎖全部高級功能，支持後續開發",
        lifetime: "買斷", lifetimeDesc: "一次購買，永久使用", annual: "年付", annualDesc: "暢享全部更新",
        rec: "超值", priceLife: "¥18.00", priceAnnual: "¥6.00", unit: "/年",
        buy: "立即購買", restore: "恢復購買", privacy: "隱私政策", terms: "使用條款",
        tags: ["防休眠", "護眼", "活動", "補水", "未來新功能"],
      },
    },
    en: {
      caffeinate: "Caffeinate", eyecare: "Eye Care", stretch: "Stretch", hydration: "Hydration", settings: "Settings…",
      duration: "Duration", actions: "Actions", status: "Status", interval: "Interval",
      d30: "30 min", d1: "1 hr", d2: "2 hr", dIndef: "Indefinite",
      mode1: "Keep Awake & Display On", mode2: "Keep Awake & Allow Display Sleep", inst: "Keep Awake & Turn Off Display Now",
      nextMins: (n) => `Next break: ${n} mins`, today: (n) => `Today: ${n} breaks`,
      offEyecare: "Break reminder is off", start: "Start", stop: "Stop",
      notes: {
        eyecare: "Look away from the screen for 20 seconds to rest your eyes.",
        stretch: "Time to stand up and stretch your body.",
        hydration: "Don't forget to drink some water!",
      },
      i20: "20 min", i30: "30 min", i45: "45 min", i1: "1 hr", i2: "2 hr",
      tabs: ["Eye Care", "Stretch", "Hydration", "Settings"],
      mbMenus: ["Finder", "File", "Edit", "View", "Go", "Window", "Help"],
      pro: {
        badge: "PRO", title: "Wakey Pro", sub: "Unlock all premium features and support future development",
        lifetime: "Lifetime", lifetimeDesc: "One-time purchase, use forever", annual: "Annual", annualDesc: "All updates included",
        rec: "BEST VALUE", priceLife: "$2.99", priceAnnual: "$0.99", unit: "/year",
        buy: "Purchase Now", restore: "Restore Purchase", privacy: "Privacy Policy", terms: "Terms of Use",
        tags: ["Caffeinate", "Eye Care", "Stretch", "Hydration", "Future features"],
      },
    },
  };

  const TINT = {
    caffeinate: ["#ff9f0a", "rgba(255,159,10,0.16)"],
    eyecare: ["#30d158", "rgba(48,209,88,0.16)"],
    stretch: ["#8b7bff", "rgba(139,123,255,0.18)"],
    hydration: ["#0a84ff", "rgba(10,132,255,0.18)"],
  };
  const P_ICON = { caffeinate: "bolt", eyecare: "eye", stretch: "figure", hydration: "drop" };

  const SVG = {
    bolt: '<svg viewBox="0 0 24 24" fill="currentColor"><polygon points="13 2 3 14 12 14 11 22 21 10 12 10 13 2"/></svg>',
    eye: '<svg viewBox="0 0 24 24" fill="currentColor"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3" fill="#121218"/></svg>',
    figure: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="5" r="2.6" fill="currentColor" stroke="none"/><path d="M12 8.5v5"/><path d="M8 17l4-4 4 4"/><path d="M8 13.5h8"/></svg>',
    drop: '<svg viewBox="0 0 24 24" fill="currentColor"><path d="M12 2.69l5.66 5.66a8 8 0 1 1-11.31 0z"/></svg>',
    gear: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 1 1-2.83 2.83l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-4 0v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 1 1-2.83-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1 0-4h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 1 1 2.83-2.83l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 4 0v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 1 1 2.83 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 0 4h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>',
    clock: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>',
    checkCircle: '<svg viewBox="0 0 24 24" fill="currentColor"><circle cx="12" cy="12" r="10" opacity="0.35"/><path d="M8.5 12.2l2.4 2.4 4.8-5" fill="none" stroke="#fff" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>',
    moon: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/></svg>',
    moonFill: '<svg viewBox="0 0 24 24" fill="currentColor"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z"/></svg>',
    sun: '<svg viewBox="0 0 24 24" fill="currentColor"><circle cx="12" cy="12" r="4.4"/><g fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round"><path d="M12 1.5v2.2M12 20.3v2.2M4.6 4.6l1.6 1.6M17.8 17.8l1.6 1.6M1.5 12h2.2M20.3 12h2.2M4.6 19.4l1.6-1.6M17.8 6.2l1.6-1.6"/></g></svg>',
    power: '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.1" stroke-linecap="round"><path d="M18.36 6.64a9 9 0 1 1-12.73 0"/><line x1="12" y1="2" x2="12" y2="11"/></svg>',
    play: '<svg viewBox="0 0 24 24" fill="currentColor"><polygon points="6 3 21 12 6 21 6 3"/></svg>',
    stop: '<svg viewBox="0 0 24 24" fill="currentColor"><rect x="5.5" y="5.5" width="13" height="13" rx="2"/></svg>',
    bell: '<svg viewBox="0 0 24 24" fill="currentColor"><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/><path d="M13.73 21a2 2 0 0 1-3.46 0"/></svg>',
    wifi: '<svg viewBox="0 0 24 24" width="15" height="12" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M5 12.55a11 11 0 0 1 14.08 0"/><path d="M1.42 9a16 16 0 0 1 21.16 0"/><path d="M8.53 16.11a6 6 0 0 1 6.95 0"/><circle cx="12" cy="20" r="1" fill="currentColor" stroke="none"/></svg>',
    battery: '<svg viewBox="0 0 24 24" width="24" height="12" fill="none" stroke="currentColor" stroke-width="1.6"><rect x="1" y="6" width="18" height="12" rx="3"/><rect x="3.2" y="8.2" width="11" height="7.6" rx="1.8" fill="currentColor" stroke="none"/><line x1="23" y1="13" x2="23" y2="11" stroke-linecap="round"/></svg>',
    statusIcons: '<svg viewBox="0 0 62 14" fill="none"><rect x="0" y="7" width="3" height="5" rx="1" fill="currentColor"/><rect x="5" y="5" width="3" height="7" rx="1" fill="currentColor"/><rect x="10" y="3" width="3" height="9" rx="1" fill="currentColor"/><rect x="15" y="1" width="3" height="11" rx="1" fill="currentColor"/><path d="M27.5 5.2a8.5 8.5 0 0 1 11 0" stroke="currentColor" stroke-width="1.9" stroke-linecap="round"/><path d="M30 8.2a5 5 0 0 1 6 0" stroke="currentColor" stroke-width="1.9" stroke-linecap="round"/><circle cx="33" cy="11.4" r="1.5" fill="currentColor"/><rect x="44" y="2.5" width="15" height="9" rx="3" stroke="currentColor" stroke-width="1.2"/><rect x="46" y="4.5" width="8" height="5" rx="1.4" fill="currentColor"/><path d="M60.5 5.5v3" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/></svg>',
  };

  const icon = (name, color) => `<span style="color:${color};display:inline-flex">${SVG[name]}</span>`;

  /* ---------- Mac：菜单栏 ---------- */

  const menubar = (p, lang) => `
    <div class="menubar"><span style="font-size:14px"></span>
      ${p.mbMenus.map((m) => `<span>${m}</span>`).join("")}
      <div class="mb-right">${icon("bell", "var(--tint)")}${icon("wifi", "rgba(255,255,255,0.8)")}${icon("battery", "rgba(255,255,255,0.8)")}</div>
    </div>`;

  /* ---------- Mac：弹窗视图 ---------- */

  const popIntro = (p) => `
    <div class="popover">
      <div class="pop-sec" style="padding-top:8px">
        <div class="pop-row on">${icon("bolt", TINT.caffeinate[0])}<span>${p.caffeinate}</span><span class="dot on" style="--dtint:${TINT.caffeinate[0]}"></span></div>
        <div class="pop-row">${icon("eye", TINT.eyecare)}<span>${p.eyecare}</span><span class="dot on" style="--dtint:${TINT.eyecare[0]}"></span></div>
        <div class="pop-row">${icon("figure", TINT.stretch)}<span>${p.stretch}</span><span class="dot off"></span></div>
        <div class="pop-row">${icon("drop", TINT.hydration)}<span>${p.hydration}</span><span class="dot on" style="--dtint:${TINT.hydration[0]}"></span></div>
      </div>
      <div class="pop-div"></div>
      <div class="pop-sec">
        <div class="pop-row">${icon("gear", "rgba(255,255,255,0.72)")}<span>${p.settings}</span></div>
      </div>
    </div>`;

  const popCaffeinate = (p) => `
    <div class="popover" style="width:312px">
      <div class="pop-head">${icon("bolt", TINT.caffeinate[0])}<span>${p.caffeinate}</span></div>
      <div class="pop-sec">
        <div class="sec-label">${p.duration}</div>
        <div class="chips">
          <span class="chip">${p.d30}</span><span class="chip on">${p.d1}</span><span class="chip">${p.d2}</span><span class="chip">${p.dIndef}</span>
        </div>
      </div>
      <div class="pop-div"></div>
      <div class="pop-sec">
        <div class="sec-label">${p.actions}</div>
        <div class="mode-row on">${icon("sun", TINT.caffeinate[0])}<span class="m-title">${p.mode1}</span><span class="ck"></span></div>
        <div class="mode-row">${icon("moonFill", TINT.hydration[0])}<span class="m-title">${p.mode2}</span><span class="ck"></span></div>
        <div class="inst-row">${icon("power", "#af52de")}<span class="m-title">${p.inst}</span></div>
      </div>
    </div>`;

  const reminderPop = (p, key, mins, todayN, intervals) => {
    const tint = TINT[key][0];
    return `
    <div class="popover" style="width:308px">
      <div class="pop-head">${icon(P_ICON[key], tint)}<span>${p[key]}</span><span class="pop-ctl stop">${p.stop}</span></div>
      <div class="pop-sec">
        <div class="sec-label">${p.status}</div>
        <div class="st-count">${icon("clock", tint)}${p.nextMins(mins)}</div>
        <div class="st-sub">${icon("checkCircle", tint)}${p.today(todayN)}</div>
      </div>
      <div class="pop-div"></div>
      <div class="pop-sec">
        <div class="sec-label">${p.interval}</div>
        <div class="chips">${intervals.map((iv, i) => `<span class="chip${i === 0 ? " on" : ""}">${iv}</span>`).join("")}</div>
      </div>
    </div>`;
  };

  const popEyecare = (p) => reminderPop(p, "eyecare", 14, 3, [p.i20, p.i30, p.i1]);
  const popStretch = (p) => reminderPop(p, "stretch", 38, 2, [p.i30, p.i45, p.i1]);
  const popHydration = (p) => reminderPop(p, "hydration", 45, 5, [p.i30, p.i45, p.i1, p.i2]);

  const macView = (view, p) => {
    if (view === "pro") {
      const pr = p.pro;
      return `
        <div class="buy-body">
          <div class="buy-titlebar"><div class="traffic"><i></i><i></i><i></i></div><div class="tt">${pr.title}</div></div>
          <div class="buy-head">
            <div class="pro-badge">${SVG.bolt}${pr.badge}</div>
            <div class="buy-title">${pr.title}</div>
            <div class="buy-sub">${pr.sub}</div>
          </div>
          <div class="buy-options">
            <div class="opt-card rec"><span class="opt-badge">${pr.rec}</span><span class="opt-radio"></span>
              <div class="opt-info"><div class="opt-name">${pr.lifetime}</div><div class="opt-desc">${pr.lifetimeDesc}</div></div>
              <div class="opt-price">${pr.priceLife}</div></div>
            <div class="opt-card"><span class="opt-radio"></span>
              <div class="opt-info"><div class="opt-name">${pr.annual}</div><div class="opt-desc">${pr.annualDesc}</div></div>
              <div class="opt-price">${pr.priceAnnual}<span class="unit">${pr.unit}</span></div></div>
          </div>
          <div class="buy-tags">${pr.tags.map((t) => `<span class="buy-tag"><svg viewBox="0 0 24 24" fill="none" stroke="#30d158" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"><polyline points="20 6 9 17 4 12"/></svg>${t}</span>`).join("")}</div>
          <div class="buy-foot"><div class="buy-btn">${pr.buy}</div>
            <div class="buy-restore"><b>${pr.restore}</b><span>·</span><b>${pr.privacy}</b><span>·</span><b>${pr.terms}</b></div></div>
        </div>`;
    }
    const DOCK = ["#2f7cd6", "#34c759", "#ff9f0a", "#8b7bff", "#5ac8fa", "#e8e8ec"]
      .map((c) => `<i style="background:${c}"></i>`).join("");
    return menubar(p)
      + `<div class="mac-desktop"><div class="dock">${DOCK}</div></div>`
      + { intro: popIntro, caffeinate: popCaffeinate, eyecare: popEyecare, stretch: popStretch, hydration: popHydration }[view](p);
  };

  /* ---------- 移动端视图 ---------- */

  const mTabbar = (p, active) => {
    const tabs = [
      ["eyecare", "eye"], ["stretch", "figure"], ["hydration", "drop"], ["settings", "gear"],
    ];
    return `<div class="m-tabbar">${tabs.map(([k, ic], i) => `<span class="m-tab${i === active ? " on" : ""}">${icon(ic, "currentColor")}${p.tabs[i]}</span>`).join("")}</div>`;
  };

  let assetBase = "../../assets";

  const mobileReminder = (p, key, { running, mins, todayN, intervals }) => {
    const [tint, tintBg] = TINT[key];
    return `
      ${running ? `<div class="m-note"><img src="${assetBase}/wakey-icon.png" alt=""><div class="nx"><div class="nt">${p[key]}</div><div class="nb">${p.notes[key]}</div></div><span class="ntime">9:41</span></div>` : ""}
      <div class="m-body${running ? " has-note" : ""}">
        <div class="m-card">
          <div class="m-head">${icon(P_ICON[key], tint)}<span>${p[key]}</span></div>
          ${running
            ? `<div class="m-count">${icon("clock", tint)}${p.nextMins(mins)}</div>
               <div class="m-today">${icon("checkCircle", tint)}${p.today(todayN)}</div>`
            : `<div class="m-off">${icon("moon", "currentColor")}${p.offEyecare}</div>`}
        </div>
        <div class="m-chips-label">${p.interval}</div>
        <div class="m-chips">${intervals.map((iv, i) => `<span class="m-chip${i === 0 ? " on" : ""}">${iv}</span>`).join("")}</div>
        <div class="m-action ${running ? "stop" : "start"}">${running ? icon("stop", "#fff") + p.stop : icon("play", "#fff") + p.start}</div>
      </div>`;
  };

  const mobileView = (platform, view, p) => {
    const key = view === "intro" ? "eyecare" : view;
    const [tint, tintBg] = TINT[key];
    if (view === "intro") {
      return `<div style="--tint:${tint};--tint-bg:${tintBg}">${mobileReminder(p, key, { running: false, intervals: [p.i20, p.i30, p.i1] })}${mTabbar(p, 0)}</div>`;
    }
    const spec = {
      eyecare: { mins: 14, todayN: 3, intervals: [p.i20, p.i30, p.i1] },
      stretch: { mins: 38, todayN: 2, intervals: [p.i30, p.i45, p.i1] },
      hydration: { mins: 45, todayN: 5, intervals: [p.i30, p.i45, p.i1, p.i2] },
    }[view];
    const idx = { eyecare: 0, stretch: 1, hydration: 2 }[view];
    return `<div style="--tint:${tint};--tint-bg:${tintBg}">${mobileReminder(p, key, { running: true, ...spec })}${mTabbar(p, idx)}</div>`;
  };

  /* ---------- 入口 ---------- */

  const statusbar = () => `<div class="statusbar"><span>9:41</span><span class="icons">${SVG.statusIcons}</span></div>`;

  window.renderWakey = (cfg) => {
    const p = PACKS[cfg.lang];
    assetBase = cfg.assetBase || "../../assets";
    const screen = document.getElementById(cfg.target || "screen");
    if (cfg.platform === "iphone") {
      screen.innerHTML = `<div class="phone-notch"></div>${statusbar()}<div class="phone-scale">${mobileView(cfg.platform, cfg.view, p)}</div><div class="home-indicator"></div>`;
    } else if (cfg.platform === "ipad") {
      screen.innerHTML = `<div class="pad-menubar"><span>09:41&ensp;Wakey</span><span class="icons">${SVG.statusIcons}</span></div>${mobileView(cfg.platform, cfg.view, p)}`;
    } else {
      screen.innerHTML = macView(cfg.view, p);
    }
  };
})();
