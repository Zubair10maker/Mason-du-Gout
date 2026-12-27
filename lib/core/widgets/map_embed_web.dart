import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

final Set<String> _registered = {};

/// Google Maps embed rendered as an HTML iframe on web.
Widget buildMapEmbed(String url, {double height = 420}) {
  final viewType = 'mdg-map-${url.hashCode}';
  if (!_registered.contains(viewType)) {
    ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
      final iframe = web.HTMLIFrameElement()
        ..src = url
        ..style.border = '0'
        ..style.width = '100%'
        ..style.height = '100%'
        ..setAttribute('loading', 'lazy')
        ..setAttribute('title', 'Maison du Goût location map')
        ..setAttribute('referrerpolicy', 'no-referrer-when-downgrade');
      return iframe;
    });
    _registered.add(viewType);
  }
  return SizedBox(height: height, width: double.infinity, child: HtmlElementView(viewType: viewType));
}
