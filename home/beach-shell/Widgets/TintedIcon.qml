// An app's icon in the colours of the profile. The icon's main colour becomes
// `tint`, lighter parts go towards the text colour and darker ones towards the
// background, so the drawing stays readable. Small red marks (errors) stay red,
// and with `statusIcon` a whole red icon does too.
import QtQuick
import qs.Common

Item {
    id: root
    property string source
    property color tint: Theme.primary
    property bool statusIcon: false

    readonly property var look: [tint, Theme.text, Theme.surface, Theme.error]
    onLookChanged: canvas.requestPaint()
    onVisibleChanged: if (visible) canvas.requestPaint()

    // only there to load the icon, and as a fallback
    Image {
        id: original
        anchors.fill: parent
        sourceSize: Qt.size(canvas.width, canvas.height)
        source: root.source
        visible: !canvas.done
        onStatusChanged: canvas.load()
        onSourceChanged: canvas.load()
    }
    Canvas {
        id: canvas
        property bool done: false
        property string loaded: ""

        anchors.centerIn: parent
        // drawn at twice the size, sharp on scaled screens too
        width: Math.round(root.width * 2)
        height: Math.round(root.height * 2)
        scale: 0.5
        opacity: done ? 1 : 0 // a hidden canvas never paints

        function load() {
            if (original.status !== Image.Ready)
                return;
            if (loaded && loaded !== root.source)
                unloadImage(loaded);
            loaded = root.source;
            if (isImageLoaded(loaded))
                requestPaint();
            else
                loadImage(loaded);
        }
        onAvailableChanged: load()
        onImageLoaded: requestPaint()
        onPaint: {
            if (!loaded || !isImageLoaded(loaded))
                return;
            const ctx = getContext("2d");
            ctx.reset();
            ctx.drawImage(loaded, 0, 0, width, height);
            const image = ctx.getImageData(0, 0, width, height);
            recolour(image.data);
            ctx.clearRect(0, 0, width, height);
            ctx.putImageData(image, 0, 0, 0, 0, width, height); // draws nothing without the size
            done = true;
        }

        function recolour(px) {
            const luma = i => (0.299 * px[i] + 0.587 * px[i + 1] + 0.114 * px[i + 2]) / 255;
            const isRed = i => px[i] > 150 && px[i] > 1.8 * px[i + 1] && px[i] > 1.6 * px[i + 2];
            const bins = new Array(16).fill(0);
            let solid = 0, red = 0;
            for (let i = 0; i < px.length; i += 4) {
                if (px[i + 3] < 128)
                    continue;
                solid++;
                if (isRed(i))
                    red++;
                bins[Math.min(15, Math.floor(luma(i) * 16))]++;
            }
            const keepRed = red > 0 && (root.statusIcon || red < solid * 0.4);
            const main = (bins.indexOf(Math.max(...bins)) + 0.5) / 16;
            const [tint, light, dark, error] = root.look;
            for (let i = 0; i < px.length; i += 4) {
                if (!px[i + 3])
                    continue;
                const l = luma(i);
                const base = keepRed && isRed(i) ? error : tint;
                const to = l > main ? light : dark;
                const t = Math.min(1, Math.max(0, Math.abs(l - main) - 0.05) / (0.6 * Math.max(0.25, l > main ? 1 - main : main)));
                px[i] = 255 * (base.r + (to.r - base.r) * t);
                px[i + 1] = 255 * (base.g + (to.g - base.g) * t);
                px[i + 2] = 255 * (base.b + (to.b - base.b) * t);
            }
        }
    }
}
