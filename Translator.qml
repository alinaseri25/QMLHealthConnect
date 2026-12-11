import QtQuick

QtObject {
    id: translator

    // زبان فعال (نام فایل بدون پسوند)
    property string language: "IR-Fa"

    // محتوای JSON بارگذاری‌شده
    property var strings: ({})

    // آیا زبان راست‌به‌چپ است
    property bool isRtl: false

    // مرجع اختیاری به Backend برای خواندن فایل از qrc
    property var backend: null

    // لیست زبان‌های موجود (نام فایل بدون پسوند)
    property var availableLanguages: ["US-En", "IR-Fa", "SA-Ar", "CN-Zh"]

    readonly property var rtlLanguages: ["IR-Fa", "SA-Ar"]

    // بارگذاری فایل زبان از qrc
    function load(code) {
        var text = ""

        // اول از Backend (مطمئن‌ترین راه روی اندروید)
        if (backend)
            text = backend.readResourceText(":/lang/" + code + ".lang")

        // در نبود Backend، با XMLHttpRequest از qrc بخوان
        if (!text) {
            var xhr = new XMLHttpRequest()
            xhr.open("GET", "qrc:/lang/" + code + ".lang", false)
            try {
                xhr.send()
            } catch (e) {
                console.warn("Translator: cannot open", code, e)
                return false
            }
            var okStatus = (xhr.status === 0 || (xhr.status >= 200 && xhr.status < 300))
            if (okStatus)
                text = xhr.responseText
        }

        if (!text) {
            console.warn("Translator: failed to load", code)
            return false
        }

        try {
            strings = JSON.parse(text)
        } catch (e2) {
            console.warn("Translator: JSON parse error in", code, e2)
            return false
        }

        language = code
        isRtl = rtlLanguages.indexOf(code) >= 0
        return true
    }

    // گرفتن گره خام (رشته/آرایه/آبجکت) با مسیر نقطه‌ای
    function tv(path) {
        var parts = path.split(".")
        var node = strings
        for (var i = 0; i < parts.length; i++) {
            if (node === undefined || node === null)
                return undefined
            node = node[parts[i]]
        }
        return node
    }

    // ترجمه یک کلید؛ در صورت نبود، fallback یا خود مسیر برگردانده می‌شود
    function t(path, fallback) {
        var node = tv(path)
        if (typeof node === "string")
            return node
        return fallback !== undefined ? fallback : path
    }

    // گرفتن آرایه (برای model های ComboBox/Repeater)
    function list(path) {
        var node = tv(path)
        return Array.isArray(node) ? node : []
    }

    // ترجمه با جایگزینی {0}, {1}, ...
    function tf(path, args) {
        var s = t(path)
        if (!args)
            return s
        for (var i = 0; i < args.length; i++)
            s = s.split("{" + i + "}").join(String(args[i]))
        return s
    }

    Component.onCompleted: load(language)
}
