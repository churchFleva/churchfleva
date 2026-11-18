// Automatic FlutterFlow imports
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/backend/supabase/supabase.dart';
import '/actions/actions.dart' as action_blocks;
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

import 'dart:math';

class Demobuildstickers extends StatefulWidget {
  const Demobuildstickers({
    super.key,
    this.width,
    this.height,
    required this.setLayer,
    this.categoryColor = const Color(0xFF424242),
  });

  final double? width;
  final double? height;
  final Function(Widget) setLayer;
  final Color categoryColor;

  @override
  State<Demobuildstickers> createState() => _DemobuildstickersState();
}

class _DemobuildstickersState extends State<Demobuildstickers> {
  final ScrollController _scrollController = ScrollController();
  final List<String> demoTitles = [
    'Recent',
    'Favorites',
    'Shapes',
    'Funny',
    'Boring',
    'Frog',
    'Snow',
    'More'
  ];
  bool _isLoading = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _showLoading() {
    setState(() {
      _isLoading = true;
    });
  }

  void _hideLoading() {
    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> slivers = [];
    int offset = 0;

    for (var element in demoTitles) {
      slivers.addAll([
        SliverPadding(
          padding: const EdgeInsets.only(bottom: 4),
          sliver: SliverToBoxAdapter(
            child: Text(
              element,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
        _buildDemoStickers(offset),
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ]);
      offset += 20;
    }

    return Stack(
      children: [
        SizedBox(
          width: widget.width,
          height: widget.height,
          child: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8.0, 8.0, 8.0, 0),
                  child: CustomScrollView(
                    controller: _scrollController,
                    slivers: slivers,
                  ),
                ),
              ),
              Container(
                height: 50,
                color: widget.categoryColor,
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.watch_later_outlined),
                      color: Colors.white,
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.mood),
                      color: Colors.white,
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.pets),
                      color: Colors.white,
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(Icons.coronavirus),
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (_isLoading)
          Container(
            color: Colors.black54,
            width: widget.width,
            height: widget.height,
            child: const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ),
      ],
    );
  }

  SliverGrid _buildDemoStickers(int offset) {
    return SliverGrid.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 80,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      itemCount: max(3, 3 + offset % 6),
      itemBuilder: (context, index) {
        String url =
            'https://picsum.photos/id/${offset + (index + 3) * 3}/2000';
        var stickerWidget = ClipRRect(
          borderRadius: BorderRadius.circular(7),
          child: Image.network(
            url,
            width: 120,
            height: 120,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              return AnimatedSwitcher(
                layoutBuilder: (currentChild, previousChildren) {
                  return SizedBox(
                    width: 120,
                    height: 120,
                    child: Stack(
                      fit: StackFit.expand,
                      alignment: Alignment.center,
                      children: <Widget>[
                        ...previousChildren,
                        if (currentChild != null) currentChild,
                      ],
                    ),
                  );
                },
                duration: const Duration(milliseconds: 200),
                child: loadingProgress == null
                    ? child
                    : Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                        ),
                      ),
              );
            },
          ),
        );
        return GestureDetector(
          onTap: () async {
            _showLoading();
            try {
              await precacheImage(NetworkImage(url), context);
              widget.setLayer(stickerWidget);
            } catch (e) {
              // Handle error if needed
              debugPrint('Error loading sticker: $e');
            } finally {
              _hideLoading();
            }
          },
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: stickerWidget,
          ),
        );
      },
    );
  }
}