import QtQuick

Column {
    id: root

    property int size: 52
    readonly property var shade: ({
            ".": "#1c1c1c",
            "o": "#242424",
            "+": "#2b2b2b",
            "=": "#323232",
            "*": "#3a3a3a",
            "B": "#444444",
            "O": "#4e4e4e",
            "X": "#585858",
            "@": "#626262",
            "S": "#777777",
            "E": "#ededed"
        })

    function row(line, y, last) {
        let out = "";
        for (let x = 0; x < line.length; x++) {
            const ch = line[x];
            if (ch === " ") {
                out += "&nbsp;";
                continue;
            }
            const edge = y === 0 || y === last || x === 0 || x === line.length - 1;
            const c = edge ? "#181818" : (shade[ch] || "#181818");
            out += `<span style="color:${c}">${ch === "<" ? "&lt;" : ch === ">" ? "&gt;" : ch === "&" ? "&amp;" : ch}</span>`;
        }
        return out;
    }

    Repeater {
        model: Sys.randomart

        Text {
            required property string modelData
            required property int index

            height: root.size
            text: root.row(modelData, index, Sys.randomart.length - 1)
            textFormat: Text.RichText
            font.family: Ink.mono
            font.pixelSize: root.size
            font.weight: Font.Medium
        }
    }
}
