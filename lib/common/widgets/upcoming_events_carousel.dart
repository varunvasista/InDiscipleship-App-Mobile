import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:indiscipleship/core/theme/app_colors.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../features/events/data/models/community_event_model.dart';
import '../../features/events/providers/community_event_providers.dart';


class UpcomingEventsCarousel extends ConsumerStatefulWidget {
  const UpcomingEventsCarousel({super.key});

  @override
  ConsumerState<UpcomingEventsCarousel> createState() =>
      _UpcomingEventsCarouselState();
}

class _UpcomingEventsCarouselState
    extends ConsumerState<UpcomingEventsCarousel> {
  final PageController _pageController = PageController();
  Timer? _timer;
  List<String> _eventIds = const [];
  int _currentPage = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoSlide(List<CommunityEvent> events) {
    final ids = events.map((event) => event.id).toList();
    if (listEquals(ids, _eventIds)) return;

    _timer?.cancel();
    _eventIds = ids;
    _currentPage = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pageController.hasClients) {
        _pageController.jumpToPage(0);
      }
    });
    if (events.length < 2) return;

    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || !_pageController.hasClients || _eventIds.length < 2) {
        return;
      }
      final nextPage = (_currentPage + 1) % _eventIds.length;
      _pageController.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    });
  }

  Future<void> _openRegistration(
    BuildContext context,
    String registrationLink,
  ) async {
    final uri = Uri.tryParse(registrationLink);
    if (uri == null ||
        !uri.hasScheme ||
        (uri.scheme != 'https' && uri.scheme != 'http')) {
      _showError(context, 'This event has an invalid registration link.');
      return;
    }

    try {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!opened && context.mounted) {
        _showError(context, 'Could not open the registration link.');
      }
    } catch (error) {
      if (context.mounted) {
        _showError(context, 'Could not open the registration link: $error');
      }
    }
  }

  void _showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final eventsAsync = ref.watch(upcomingCommunityEventsProvider);
    return eventsAsync.when(
      loading: () => const SizedBox(
        height: 190,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          'Could not load upcoming events: $error',
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
      data: (events) {
        _startAutoSlide(events);
        if (events.isEmpty) return const SizedBox.shrink();

        final theme = Theme.of(context);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
               SizedBox(height: 40),
           
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'UPCOMING EVENTS',
                style: GoogleFonts.inter(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            SizedBox(
              height: 254,
              child: PageView.builder(
                controller: _pageController,
                itemCount: events.length,
                onPageChanged: (page) {
                  if (mounted) setState(() => _currentPage = page);
                },
                itemBuilder: (context, index) => _EventSlide(
                  event: events[index],
                  onRegister: () => _openRegistration(
                      context, events[index].registrationLink),
                ),
              ),
            ),
            if (events.length > 1) ...[
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  events.length,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: index == _currentPage ? 18 : 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      color: index == _currentPage
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _EventSlide extends StatelessWidget {
  final CommunityEvent event;
  final VoidCallback onRegister;

  const _EventSlide({
    required this.event,
    required this.onRegister,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = event.eventDateTime;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (event.imageUrl != null && event.imageUrl!.trim().isNotEmpty)
            Image.network(
              event.imageUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _fallbackBackground(theme),
            )
          else
            _fallbackBackground(theme),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.08),
                  Colors.black.withValues(alpha: 0.2),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.topRight,
                    child: FilledButton.tonalIcon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primaryGold,
                        foregroundColor: Colors.black,
                        disabledBackgroundColor: Colors.grey.shade300,
                        disabledForegroundColor: Colors.grey.shade600,
                      ),
                      onPressed: event.registrationLink.trim().isEmpty
                          ? null
                          : onRegister,
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: const Text('Register'),
                    ),
                  ),
                ),
                Text(
                  event.title.isEmpty ? 'Upcoming Event' : event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    color: Colors.black,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if ((event.location ?? '').trim().isNotEmpty ||
                    (event.notes ?? '').trim().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    [
                      if ((event.location ?? '').trim().isNotEmpty)
                        event.location!.trim(),
                      if ((event.notes ?? '').trim().isNotEmpty)
                        event.notes!.trim(),
                    ].join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      color: Colors.black.withValues(alpha: 0.85),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        color: Colors.black, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${DateFormat('EEE, MMM d').format(date)}  •  ${DateFormat.jm().format(date)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.manrope(
                          color: Colors.black,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primaryContainer
                            .withValues(alpha:  0.35),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: theme.colorScheme.primary.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Text(
                        _priceLabel(event.price),
                        style: GoogleFonts.manrope(
                          color: Colors.black,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackBackground(ThemeData theme) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              theme.colorScheme.primary.withValues(alpha: 0.85),
              theme.colorScheme.tertiary.withValues(alpha: 0.85),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      );

  String _priceLabel(double? price) {
    if (price == null || price == 0) return 'Free';
    return NumberFormat.currency(
      locale: 'en_US',
      symbol: r'$',
      decimalDigits: price == price.truncateToDouble() ? 0 : 2,
    ).format(price);
  }
}
