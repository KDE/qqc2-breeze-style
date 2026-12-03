/*
    SPDX-FileCopyrightText: 2025 Manuel Alcaraz Zambrano <manuel@alcarazzam.dev>
    SPDX-FileCopyrightText: 2019 Carl-Lucien Schwan <carl@carlschwan.eu>
    SPDX-FileCopyrightText: 2022 Felipe Kinoshita <kinofhek@gmail.com>
    SPDX-FileCopyrightText: 2017 Marco Martin <mart@kde.org>
    SPDX-FileCopyrightText: 2025 The Qt Company Ltd.

    SPDX-License-Identifier: LGPL-3.0-only OR GPL-2.0-or-later

    Based on the code of TextField, ComboBox and Kirigami.SearchField.
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T

import org.kde.kirigami as Kirigami
import org.kde.breeze.impl as Impl

T.SearchField {
    id: controlRoot

    Kirigami.Theme.colorSet: Kirigami.Theme.View
    Kirigami.Theme.inherit: !background || !background.visible

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentItem.contentHeight + topPadding + bottomPadding,
                             searchIndicator.implicitIndicatorHeight,
                             clearIndicator.implicitIndicatorHeight)

    padding: Kirigami.Units.largeSpacing
    leftPadding: Impl.Units.mediumHorizontalPadding + (controlRoot.mirrored
        ? (clearIndicator.indicator && clearIndicator.indicator.visible ? clearIndicator.indicator.width : 0)
        : (searchIndicator.indicator && searchIndicator.indicator.visible ? searchIndicator.indicator.width + Kirigami.Units.smallSpacing : 0))
    rightPadding: Impl.Units.mediumHorizontalPadding + (controlRoot.mirrored
        ? (searchIndicator.indicator && searchIndicator.indicator.visible ? searchIndicator.indicator.width + Kirigami.Units.smallSpacing : 0)
        : (clearIndicator.indicator && clearIndicator.indicator.visible ? clearIndicator.indicator.width : 0))

    hoverEnabled: Application.styleHints.useHoverEffects

    Shortcut {
        enabled: controlRoot.visible && controlRoot.enabled
        onActivated: controlRoot.forceActiveFocus(Qt.ShortcutFocusReason)
        sequences: [StandardKey.Find]
    }

    delegate: ItemDelegate {
        required property var model
        required property int index
        width: ListView.view.width
        text: model[controlRoot.textRole]
        highlighted: controlRoot.highlightedIndex === index

        Kirigami.Theme.colorSet: controlRoot.Kirigami.Theme.inherit ? controlRoot.Kirigami.Theme.colorSet : Kirigami.Theme.View
        Kirigami.Theme.inherit: controlRoot.Kirigami.Theme.inherit
    }

    searchIndicator.indicator: Kirigami.Icon {
        x: controlRoot.mirrored ? controlRoot.width - width - Kirigami.Units.smallSpacing * 2 : Kirigami.Units.smallSpacing * 2
        anchors.verticalCenter: controlRoot.verticalCenter
        anchors.verticalCenterOffset: Math.round((controlRoot.topPadding - controlRoot.bottomPadding) / 2)
        implicitHeight: Kirigami.Units.iconSizes.sizeForLabels
        implicitWidth: Kirigami.Units.iconSizes.sizeForLabels
        color: Kirigami.Theme.disabledTextColor

        source: "search-symbolic"
    }

    clearIndicator.indicator: ToolButton {
        x: controlRoot.mirrored ? 0 : controlRoot.width - width
        anchors.verticalCenter: controlRoot.verticalCenter

        text: qsTr("Clear search")
        display: T.ToolButton.IconOnly
        visible: controlRoot.text.length > 0
        focusPolicy: Qt.TabFocus

        onClicked: controlRoot.text = ""

        icon {
            color: Kirigami.Theme.textColor
            width: Kirigami.Units.iconSizes.sizeForLabels
            height: Kirigami.Units.iconSizes.sizeForLabels
            name: controlRoot.mirrored ? "edit-clear-locationbar-ltr" : "edit-clear-locationbar-rtl"
        }

        T.ToolTip.visible: (hovered || activeFocus) && (text.length > 0)
        T.ToolTip.text: text
    }

    contentItem: T.TextField {
        id: textField
        padding: 0

        EnterKey.type: Qt.EnterKeySearch

        text: controlRoot.text
        placeholderText: qsTr("Search…")
        placeholderTextColor: Kirigami.Theme.disabledTextColor

        Text {
            anchors.fill: parent
            text: textField.placeholderText
            color: textField.placeholderTextColor
            font: textField.font
            horizontalAlignment: textField.effectiveHorizontalAlignment
            verticalAlignment: textField.verticalAlignment
            elide: Text.ElideRight
            visible: textField.length === 0 && textField.preeditText.length === 0
        }

        color: controlRoot.enabled ? Kirigami.Theme.textColor : Kirigami.Theme.disabledTextColor
        selectionColor: Kirigami.Theme.highlightColor
        selectedTextColor: Kirigami.Theme.highlightedTextColor

        font: controlRoot.font
        horizontalAlignment: Text.AlignLeft
        verticalAlignment: Text.AlignVCenter
    }

    background: Impl.TextEditBackground {
        control: controlRoot
        implicitWidth: 200
        visualFocus: controlRoot.activeFocus && (
            controlRoot.focusReason === Qt.TabFocusReason ||
            controlRoot.focusReason === Qt.BacktabFocusReason ||
            controlRoot.focusReason === Qt.ShortcutFocusReason)
    }

    popup: T.Popup {
        Kirigami.OverlayZStacking.layer: Kirigami.OverlayZStacking.Menu
        Kirigami.Theme.colorSet: Kirigami.Theme.View
        Kirigami.Theme.inherit: controlRoot.Kirigami.Theme.inherit

        z: Kirigami.OverlayZStacking.z
        y: controlRoot.height + 1
        width: controlRoot.width
        implicitHeight: contentItem.implicitHeight
        topMargin: Kirigami.Units.mediumSpacing
        bottomMargin: Kirigami.Units.mediumSpacing
        modal: true
        dim: true
        closePolicy: T.Popup.CloseOnEscape | T.Popup.CloseOnPressOutside

        // Forces it to have a transparent dimmer.
        // A dimmer is needed for "click outside" to work reliably in some views
        // but default dimmer would, well, dim the contents in pure QtQuick windows,
        // like ApplicationWindow, which we don't want.
        T.Overlay.modal: Item {}

        contentItem: ScrollView {
            LayoutMirroring.enabled: controlRoot.mirrored
            LayoutMirroring.childrenInherit: true

            ScrollBar.horizontal.policy: T.ScrollBar.AlwaysOff
            ListView {
                id: listView

                // this causes us to load at least one delegate
                // this is essential in guessing the contentHeight
                // which is needed to initially resize the popup
                cacheBuffer: 1

                clip: height < contentHeight
                implicitHeight: contentHeight
                model: controlRoot.delegateModel
                delegate: controlRoot.delegate
                currentIndex: controlRoot.highlightedIndex
                highlightRangeMode: ListView.ApplyRange
                highlightMoveDuration: 0
                boundsBehavior: Flickable.StopAtBounds
            }
        }

        background: Impl.StandardRectangle {
            radius: Impl.Units.smallRadius
            color: Kirigami.Theme.backgroundColor
            border.color: Impl.Theme.separatorColor()
            border.width: Impl.Units.smallBorder

            Impl.MediumShadow {
                radius: parent.radius
            }
        }
    }
}
