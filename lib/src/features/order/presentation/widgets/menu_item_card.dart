import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:boitex_pos/src/core/utils/currency_formatter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:boitex_pos/src/features/menu/models/menu_item.dart';
import 'package:boitex_pos/src/core/theme/app_theme.dart';
import 'package:boitex_pos/src/features/connection/providers/connection_provider.dart';
import 'package:boitex_pos/l10n/generated/app_localizations.dart';
import 'package:cached_network_image/cached_network_image.dart';

class MenuItemCard extends ConsumerStatefulWidget {
  final int? tableId;
  final MenuItem item;
  final Function(MenuItem) onTap;

  const MenuItemCard({
    super.key,
    this.tableId,
    required this.item,
    required this.onTap,
  });

  @override
  ConsumerState<MenuItemCard> createState() => _MenuItemCardState();
}

class _MenuItemCardState extends ConsumerState<MenuItemCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  final List<_BurstParticle> _particles = [];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() async {
    if (!widget.item.isAvailable) return;
    
    HapticFeedback.lightImpact();
    await _controller.forward();
    await _controller.reverse();
    
    if (widget.item.modifierGroups.isEmpty) {
      _showBurst();
    }
    
    widget.onTap(widget.item);
  }

  void _showBurst() {
    setState(() {
      for (int i = 0; i < 8; i++) {
        _particles.add(_BurstParticle());
      }
    });
    Future.delayed(const Duration(milliseconds: 600), () {
      if (mounted) {
        setState(() {
          _particles.clear();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final connection = ref.watch(connectionProvider);

    return ScaleTransition(
      scale: _scaleAnimation,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _handleTap,
                  child: Stack(
                    children: [
                      // Image
                      Positioned.fill(
                        child: widget.item.imageUrl != null
                            ? _buildImage(connection)
                            : _buildPlaceholder(),
                      ),
                      
                      // Gradient Overlay
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.1),
                                Colors.black.withValues(alpha: 0.8),
                              ],
                              stops: const [0.4, 0.7, 1.0],
                            ),
                          ),
                        ),
                      ),
                      
                      // Content
                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              widget.item.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  CurrencyFormatter.format(widget.item.price),
                                  style: const TextStyle(
                                    color: Colors.amber,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                if (widget.item.dietaryTags.isNotEmpty)
                                  Row(
                                    children: widget.item.dietaryTags.map((tag) => _buildDietaryDot(tag)).toList(),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      
                      // Unavailable Overlay
                      if (!widget.item.isAvailable)
                        Positioned.fill(
                          child: Container(
                            color: Colors.white.withValues(alpha: 0.7),
                            child: Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.7),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  l10n.itemUnavailable.toUpperCase(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          ..._particles.map((p) => Positioned(
            left: 80 + p.dx,
            top: 100 + p.dy,
            child: _BurstWidget(particle: p),
          )),
        ],
      ),
    );
  }

  Widget _buildImage(PosConnectionState connection) {
    final baseUrl = connection.mode == PosMode.main 
        ? 'http://127.0.0.1:8081' 
        : 'http://${connection.serverIp}:8081';

    return CachedNetworkImage(
      imageUrl: '$baseUrl/${widget.item.imageUrl}',
      fit: BoxFit.cover,
      memCacheWidth: 400,
      placeholder: (context, url) => Container(
        color: Colors.grey[200],
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      errorWidget: (context, url, error) => _buildPlaceholder(),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryBlue.withValues(alpha: 0.1), AppTheme.primaryBlue.withValues(alpha: 0.2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Icon(Icons.restaurant_rounded, color: AppTheme.primaryBlue, size: 48),
    );
  }

  Widget _buildDietaryDot(String tag) {
    Color color;
    switch (tag.toLowerCase()) {
      case 'vegetarian': color = Colors.green; break;
      case 'spicy': color = Colors.red; break;
      case 'vegan': color = Colors.lightGreen; break;
      default: color = Colors.blue;
    }
    return Container(
      width: 8,
      height: 8,
      margin: const EdgeInsets.only(left: 4),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _BurstParticle {
  final double dx;
  final double dy;
  final Color color;
  
  _BurstParticle() 
    : dx = (DateTime.now().microsecond % 100 - 50).toDouble(),
      dy = (DateTime.now().millisecond % 100 - 50).toDouble(),
      color = [Colors.blue, Colors.amber, Colors.white, Colors.lightBlue][DateTime.now().microsecond % 4];
}

class _BurstWidget extends StatefulWidget {
  final _BurstParticle particle;
  const _BurstWidget({required this.particle});

  @override
  State<_BurstWidget> createState() => _BurstWidgetState();
}

class _BurstWidgetState extends State<_BurstWidget> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _offset;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _opacity = Tween<double>(begin: 1.0, end: 0.0).animate(_controller);
    _offset = Tween<Offset>(begin: Offset.zero, end: Offset(widget.particle.dx / 10, widget.particle.dy / 10)).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _offset,
        child: Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: widget.particle.color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}
