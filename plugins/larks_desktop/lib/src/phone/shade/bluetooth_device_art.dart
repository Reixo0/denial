/// Android's Bluetooth device icons (frameworks/base core/res drawables,
/// Apache 2.0), as SettingsLib's BluetoothUtils.getBtClassDrawable picks
/// them, and the pastel circle colours of getBtRainbowDrawableWithDescription
/// (SettingsLib bt_icon_fg_colors / bt_icon_bg_colors).
library;

import 'dart:ui' show Color;

/// ic_bt_headphones_a2dp.
const String btIconHeadphones =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="#fff" d="M12,1c-4.97,0 -9,4.03 -9,9v7c0,1.66 1.34,3 3,3h3v-8H5v-2c0,-3.87 3.13,-7 7,-7s7,3.13 7,7v2h-4v8h3c1.66,0 3,-1.34 3,-3v-7c0,-4.97 -4.03,-9 -9,-9z"/></svg>';

/// ic_bt_headset_hfp.
const String btIconHeadset =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="#fff" d="M12,1c-4.97,0 -9,4.03 -9,9v7c0,1.66 1.34,3 3,3h3v-8H5v-2c0,-3.87 3.13,-7 7,-7s7,3.13 7,7v2h-4v8h4v1h-7v2h6c1.66,0 3,-1.34 3,-3V10c0,-4.97 -4.03,-9 -9,-9z"/></svg>';

/// ic_bt_laptop.
const String btIconLaptop =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="#fff" d="M20,18c1.1,0 2,-0.9 2,-2V6c0,-1.1 -0.9,-2 -2,-2H4c-1.1,0 -2,0.9 -2,2v10c0,1.1 0.9,2 2,2H0v2h24v-2h-4zM4,6h16v10H4V6z"/></svg>';

/// ic_bt_misc_hid.
const String btIconHid =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="#fff" d="M15,7.5V2H9v5.5l3,3 3,-3zM7.5,9H2v6h5.5l3,-3 -3,-3zM9,16.5V22h6v-5.5l-3,-3 -3,3zM16.5,9l-3,3 3,3H22V9h-5.5z"/></svg>';

/// ic_bt_pointing_hid.
const String btIconPointing =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="#fff" d="M13,1.07L13,9h7c0,-4.08 -3.05,-7.44 -7,-7.93zM4,15c0,4.42 3.58,8 8,8s8,-3.58 8,-8v-4L4,11v4zM11,1.07C7.05,1.56 4,4.92 4,9h7L11,1.07z"/></svg>';

/// ic_lockscreen_ime.
const String btIconKeyboard =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="#fff" d="M20,5L4,5c-1.1,0 -1.99,0.9 -1.99,2L2,17c0,1.1 0.9,2 2,2h16c1.1,0 2,-0.9 2,-2L22,7c0,-1.1 -0.9,-2 -2,-2zM11,8h2v2h-2L11,8zM11,11h2v2h-2v-2zM8,8h2v2L8,10L8,8zM8,11h2v2L8,13v-2zM7,13L5,13v-2h2v2zM7,10L5,10L5,8h2v2zM16,17L8,17v-2h8v2zM16,13h-2v-2h2v2zM16,10h-2L14,8h2v2zM19,13h-2v-2h2v2zM19,10h-2L17,8h2v2z"/></svg>';

/// ic_phone.
const String btIconPhone =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="#fff" d="M6.62,10.79c1.44,2.83 3.76,5.14 6.59,6.59l2.2,-2.2c0.27,-0.27 0.67,-0.36 1.02,-0.24 1.12,0.37 2.33,0.57 3.57,0.57 0.55,0 1,0.45 1,1V20c0,0.55 -0.45,1 -1,1 -9.39,0 -17,-7.61 -17,-17 0,-0.55 0.45,-1 1,-1h3.5c0.55,0 1,0.45 1,1 0,1.25 0.2,2.45 0.57,3.57 0.11,0.35 0.03,0.74 -0.25,1.02l-2.2,2.2z"/></svg>';

/// ic_settings_print.
const String btIconPrint =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="#fff" d="M19,8h-1V3H6v5H5c-1.66,0 -3,1.34 -3,3v6h4v4h12v-4h4v-6C22,9.34 20.66,8 19,8zM16,19H8v-4h8V19zM16,8H8V5h8V8zM18,12.5c-0.55,0 -1,-0.45 -1,-1s0.45,-1 1,-1s1,0.45 1,1S18.55,12.5 18,12.5z"/></svg>';

/// ic_bt_hearing_aid.
const String btIconHearingAid =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="#fff" d="M17,20c-0.29,0 -0.56,-0.06 -0.76,-0.15 -0.71,-0.37 -1.21,-0.88 -1.71,-2.38 -0.51,-1.56 -1.47,-2.29 -2.39,-3 -0.79,-0.61 -1.61,-1.24 -2.32,-2.53C9.29,10.98 9,9.93 9,9c0,-2.8 2.2,-5 5,-5s5,2.2 5,5h2c0,-3.93 -3.07,-7 -7,-7S7,5.07 7,9c0,1.26 0.38,2.65 1.07,3.9 0.91,1.65 1.98,2.48 2.85,3.15 0.81,0.62 1.39,1.07 1.71,2.05 0.6,1.82 1.37,2.84 2.73,3.55 0.51,0.23 1.07,0.35 1.64,0.35 2.21,0 4,-1.79 4,-4h-2c0,1.1 -0.9,2 -2,2zM7.64,2.64L6.22,1.22C4.23,3.21 3,5.96 3,9s1.23,5.79 3.22,7.78l1.41,-1.41C6.01,13.74 5,11.49 5,9s1.01,-4.74 2.64,-6.36zM11.5,9c0,1.38 1.12,2.5 2.5,2.5s2.5,-1.12 2.5,-2.5 -1.12,-2.5 -2.5,-2.5 -2.5,1.12 -2.5,2.5z"/></svg>';

/// ic_settings_bluetooth.
const String btIconBluetooth =
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24"><path fill="#fff" d="M17.71,7.71L12,2h-1v7.59L6.41,5 5,6.41 10.59,12 5,17.59 6.41,19 11,14.41L11,22h1l5.71,-5.71 -4.3,-4.29 4.3,-4.29zM13,5.83l1.88,1.88L13,9.59L13,5.83zM14.88,16.29L13,18.17v-3.76l1.88,1.88z"/></svg>';

/// The icon for BlueZ's device `Icon` (freedesktop names): the class
/// first (computer, phone, peripheral, imaging), then the audio profile.
String btIconFor(String icon) {
  if (icon.startsWith('computer')) return btIconLaptop;
  if (icon.startsWith('phone')) return btIconPhone;
  if (icon == 'input-keyboard') return btIconKeyboard;
  if (icon == 'input-mouse' || icon == 'input-tablet') return btIconPointing;
  if (icon.startsWith('input')) return btIconHid;
  if (icon == 'printer' || icon.startsWith('camera') || icon == 'scanner') {
    return btIconPrint;
  }
  if (icon == 'audio-headset') return btIconHeadset;
  if (icon.startsWith('audio')) return btIconHeadphones;
  return btIconBluetooth;
}

/// 72% Material 900 tones, drawn over [btIconBackgrounds].
const List<Color> btIconForegrounds = <Color>[
  Color(0xb4a50e0e),
  Color(0xb40d652d),
  Color(0xb4e37400),
  Color(0xb4b06000),
  Color(0xb49c166b),
  Color(0xb4681da8),
  Color(0xb4007b83),
];

/// Material 100 tones.
const List<Color> btIconBackgrounds = <Color>[
  Color(0xfffad2cf),
  Color(0xffceead6),
  Color(0xfffeefc3),
  Color(0xfffedfc8),
  Color(0xfffdcfe8),
  Color(0xffe9d2fd),
  Color(0xffcbf0f8),
];

/// The colour pair's index for a device: Java's String.hashCode of the
/// address, `Math.abs(hash % 7)`, as Android picks it.
int btIconColorIndex(String address) {
  var hash = 0;
  for (final unit in address.codeUnits) {
    hash = (31 * hash + unit).toSigned(32);
  }
  return hash.remainder(btIconBackgrounds.length).abs();
}
