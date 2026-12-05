import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wanderstay/core/constants/app_constants.dart';
import 'package:wanderstay/core/extensions/app_extensions.dart';
import 'package:wanderstay/core/localization/app_localization.dart';
import 'package:wanderstay/features/onboarding/domain/entities/onboarding_page.dart';
import 'package:wanderstay/features/onboarding/presentation/viewmodels/onboarding_cubit.dart';
import 'package:wanderstay/features/onboarding/presentation/viewmodels/onboarding_state.dart';
import 'package:wanderstay/features/onboarding/presentation/widgets/onboarding_controls.dart';
import 'package:wanderstay/features/onboarding/presentation/widgets/onboarding_page_indicator.dart';
import 'package:wanderstay/features/onboarding/presentation/widgets/onboarding_page_item.dart';

/// Adaptive onboarding carousel view supporting Phone Portrait, Tablet Portrait,
/// Tablet Landscape, and Short Landscape (`height <= 550dp`) layouts.
///
/// Reads state from [OnboardingCubit] and synchronizes a shared [PageController]
/// while pre-caching slides 2 and 3 after the first frame to prevent pop-in.
class OnboardingView extends StatefulWidget {
  /// Creates the adaptive [OnboardingView].
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  static const double _heroRadius = 24.0;
  static const double _phoneHeroAspectRatio = 1.05;
  static const double _tabletHeroAspectRatio = 1.0;
  static const double _tabletMaxWidth = 720.0;
  static const double _tabletWidthFraction = 0.72;
  static const double _contentPaneMaxWidth = 440.0;
  static const int _tabletHeroFlex = 6;
  static const int _landscapeContentFlex = 5;

  late final PageController _pageController;
  bool _didPrecache = false;

  @override
  void initState() {
    super.initState();
    final int initialPage = context.read<OnboardingCubit>().state.currentPage;
    _pageController = PageController(initialPage: initialPage);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _didPrecache) return;
      _didPrecache = true;
      final List<OnboardingPage> pages =
          context.read<OnboardingCubit>().state.pages;
      for (final OnboardingPage page in pages.skip(1)) {
        precacheImage(AssetImage(page.imageAsset), context);
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _syncPageController(BuildContext context, int targetPage) {
    if (!_pageController.hasClients) return;
    if (_pageController.page?.round() == targetPage) return;

    if (MediaQuery.disableAnimationsOf(context)) {
      _pageController.jumpToPage(targetPage);
    } else {
      _pageController.animateToPage(
        targetPage,
        duration: const Duration(
          milliseconds: AppConstants.defaultTransitionDurationMs,
        ),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Widget _buildHeroPager(
    List<OnboardingPage> pages, {
    BorderRadius borderRadius = BorderRadius.zero,
  }) {
    return PageView.builder(
      controller: _pageController,
      itemCount: pages.length,
      onPageChanged: context.read<OnboardingCubit>().onPageChanged,
      itemBuilder: (BuildContext context, int index) {
        return OnboardingPageItem(
          page: pages[index],
          borderRadius: borderRadius,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OnboardingCubit, OnboardingState>(
      listenWhen: (OnboardingState prev, OnboardingState curr) =>
          prev.currentPage != curr.currentPage,
      listener: (BuildContext context, OnboardingState state) =>
          _syncPageController(context, state.currentPage),
      builder: (BuildContext context, OnboardingState state) {
        final AppLocalizations l10n = AppLocalization.of(context);
        final OnboardingPage activePage = state.activePage;
        final OnboardingCubit cubit = context.read<OnboardingCubit>();

        final Widget skipButton = OnboardingSkipButton(
          visible: !state.isLastPage,
          isCompleting: state.isCompleting,
          onPressed: cubit.skip,
        );

        final Widget textBlock = OnboardingTextBlock(
          title: activePage.slideKey.title(l10n),
          description: activePage.slideKey.description(l10n),
        );

        final Widget indicator = OnboardingPageIndicator(
          currentPage: state.currentPage,
          pageCount: state.pages.length,
        );

        final Widget primaryButton = OnboardingPrimaryButton(
          isLastPage: state.isLastPage,
          isCompleting: state.isCompleting,
          onPressed: cubit.nextOrComplete,
        );

        // Tablet / wide landscape (split: flex 6 : 5, centered & scrollable).
        if (context.isLandscape && !context.isCompact) {
          return _TabletLandscapeLayout(
            hero: _buildHeroPager(state.pages),
            skipButton: skipButton,
            textBlock: textBlock,
            indicator: indicator,
            primaryButton: primaryButton,
          );
        }

        // Tablet portrait (stacked, centered column with full-width Skip row).
        if (!context.isCompact) {
          return _TabletPortraitLayout(
            hero: _buildHeroPager(
              state.pages,
              borderRadius: BorderRadius.circular(_heroRadius),
            ),
            skipButton: skipButton,
            textBlock: textBlock,
            indicator: indicator,
            primaryButton: primaryButton,
          );
        }

        // Phone portrait (stacked scrollable body + pinned full-width CTA).
        return _PhonePortraitLayout(
          hero: _buildHeroPager(
            state.pages,
            borderRadius: BorderRadius.circular(_heroRadius),
          ),
          skipButton: skipButton,
          textBlock: textBlock,
          indicator: indicator,
          primaryButton: primaryButton,
        );
      },
    );
  }
}

class _PhonePortraitLayout extends StatelessWidget {
  const _PhonePortraitLayout({
    required this.hero,
    required this.skipButton,
    required this.textBlock,
    required this.indicator,
    required this.primaryButton,
  });

  final Widget hero;
  final Widget skipButton;
  final Widget textBlock;
  final Widget indicator;
  final Widget primaryButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.pagePadding,
          ),
          child: Column(
            children: <Widget>[
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: skipButton,
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      const SizedBox(height: AppConstants.itemSpacing),
                      AspectRatio(
                        aspectRatio: _OnboardingViewState._phoneHeroAspectRatio,
                        child: hero,
                      ),
                      const SizedBox(height: AppConstants.pagePadding),
                      textBlock,
                      const SizedBox(height: AppConstants.sectionSpacing),
                      indicator,
                      const SizedBox(height: AppConstants.sectionSpacing),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 0, vertical: AppConstants.itemSpacing),
                child: primaryButton,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabletPortraitLayout extends StatelessWidget {
  const _TabletPortraitLayout({
    required this.hero,
    required this.skipButton,
    required this.textBlock,
    required this.indicator,
    required this.primaryButton,
  });

  final Widget hero;
  final Widget skipButton;
  final Widget textBlock;
  final Widget indicator;
  final Widget primaryButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.pagePadding,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: skipButton,
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final double contentWidth = (constraints.maxWidth *
                          _OnboardingViewState._tabletWidthFraction)
                      .clamp(0.0, _OnboardingViewState._tabletMaxWidth);

                  return Center(
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: const EdgeInsets.all(AppConstants.pagePadding),
                      child: SizedBox(
                        width: contentWidth,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            AspectRatio(
                              aspectRatio:
                                  _OnboardingViewState._tabletHeroAspectRatio,
                              child: hero,
                            ),
                            const SizedBox(height: AppConstants.pagePadding),
                            textBlock,
                            const SizedBox(
                              height: AppConstants.sectionSpacing,
                            ),
                            indicator,
                            const SizedBox(height: AppConstants.pagePadding),
                            primaryButton,
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabletLandscapeLayout extends StatelessWidget {
  const _TabletLandscapeLayout({
    required this.hero,
    required this.skipButton,
    required this.textBlock,
    required this.indicator,
    required this.primaryButton,
  });

  final Widget hero;
  final Widget skipButton;
  final Widget textBlock;
  final Widget indicator;
  final Widget primaryButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: <Widget>[
          Expanded(
            flex: _OnboardingViewState._tabletHeroFlex,
            child: hero,
          ),
          Expanded(
            flex: _OnboardingViewState._landscapeContentFlex,
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.pagePadding),
              child: SafeArea(
                left: false,
                child: Column(
                  children: <Widget>[
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: skipButton,
                    ),
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth:
                                  _OnboardingViewState._contentPaneMaxWidth,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                textBlock,
                                const SizedBox(
                                  height: AppConstants.sectionSpacing,
                                ),
                                indicator,
                                const SizedBox(
                                  height: AppConstants.pagePadding,
                                ),
                                primaryButton,
                              ],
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
        ],
      ),
    );
  }
}
