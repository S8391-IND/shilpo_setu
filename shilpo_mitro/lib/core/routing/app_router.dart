import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import '../localization/app_localizations.dart';
import '../../features/onboarding/providers/onboarding_provider.dart';

// Onboarding & Auth
import '../../features/onboarding/screens/splash_screen.dart';
import '../../features/onboarding/screens/language_select_screen.dart';
import '../../features/onboarding/screens/role_select_screen.dart';
import '../../features/onboarding/screens/seller_auth_screen.dart';
import '../../features/onboarding/screens/buyer_auth_screen.dart';

// Seller Section
import '../../features/seller/dashboard/screens/seller_dashboard.dart';
import '../../features/seller/ai_studio/screens/camera_capture_screen.dart';
import '../../features/seller/ai_studio/screens/image_enhance_screen.dart';
import '../../features/seller/ai_studio/screens/voice_record_screen.dart';
import '../../features/seller/ai_studio/screens/listing_preview_screen.dart';
import '../../features/seller/ai_studio/screens/price_suggestion_screen.dart';
import '../../features/seller/products/screens/my_products_screen.dart';
import '../../features/seller/products/screens/product_detail_screen.dart';
import '../../features/seller/orders/screens/orders_list_screen.dart';
import '../../features/seller/orders/screens/order_detail_screen.dart';

// Business Tools (Voice Khata, B2B Quotations, Demand Forecast, Authenticity QR)
import '../../features/seller/tools/screens/business_tools_screen.dart';
import '../../features/seller/tools/screens/voice_khata_screen.dart';
import '../../features/seller/tools/screens/b2b_quotation_screen.dart';
import '../../features/seller/tools/screens/demand_forecast_screen.dart';
import '../../features/seller/tools/screens/authenticity_qr_screen.dart';

// Buyer Section
import '../../features/buyer/home/screens/buyer_home_screen.dart';
import '../../features/buyer/explore/screens/explore_screen.dart';
import '../../features/buyer/cart/screens/cart_screen.dart';
import '../../features/buyer/orders/screens/buyer_orders_screen.dart';
import '../../features/buyer/orders/screens/order_tracking_screen.dart';
import '../../features/buyer/custom_order/screens/custom_order_screen.dart';
import '../../features/buyer/custom_order/screens/custom_order_bids_screen.dart';

// Shared & Specialized Modules
import '../../features/chat/screens/conversations_screen.dart';
import '../../features/chat/screens/chat_screen.dart';
import '../../features/heritage/screens/heritage_home_screen.dart';
import '../../features/heritage/screens/craft_story_screen.dart';
import '../../features/community/screens/community_feed_screen.dart';
import '../../features/community/screens/group_project_detail_screen.dart';
import '../../features/community/screens/create_post_screen.dart';
import '../../features/leaderboard/screens/leaderboard_screen.dart';
import '../../features/tutorials/screens/tutorials_home_screen.dart';
import '../../features/financial_aid/screens/financial_aid_home_screen.dart';
import '../../features/profile/screens/profile_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/splash',
  routes: [
    // Cinematic Intro & Auth
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/language',
      builder: (context, state) => const LanguageSelectScreen(),
    ),
    GoRoute(
      path: '/language-select',
      builder: (context, state) => const LanguageSelectScreen(),
    ),
    GoRoute(
      path: '/role-select',
      builder: (context, state) => const RoleSelectScreen(),
    ),
    GoRoute(
      path: '/seller/login',
      builder: (context, state) => const SellerAuthScreen(),
    ),
    GoRoute(
      path: '/seller-auth',
      builder: (context, state) => const SellerAuthScreen(),
    ),
    GoRoute(
      path: '/buyer/login',
      builder: (context, state) => const BuyerAuthScreen(),
    ),
    GoRoute(
      path: '/buyer-auth',
      builder: (context, state) => const BuyerAuthScreen(),
    ),

    // --- SELLER APP SHELL (5 Dedicated Copilot Tabs) ---
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return Consumer(
          builder: (context, ref, child) {
            final selectedLang = ref.watch(selectedLanguageProvider);
            final loc = AppLoc(selectedLang);

            return Scaffold(
              body: navigationShell,
              bottomNavigationBar: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF140C07),
                  border: Border(top: BorderSide(color: saffronGold.withValues(alpha: 0.2), width: 1)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.5),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: BottomNavigationBar(
                  currentIndex: navigationShell.currentIndex,
                  onTap: (index) => navigationShell.goBranch(index),
                  selectedItemColor: goldenYellow,
                  unselectedItemColor: Colors.white54,
                  type: BottomNavigationBarType.fixed,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                  unselectedLabelStyle: const TextStyle(fontSize: 10),
                  items: [
                    BottomNavigationBarItem(icon: const Icon(Icons.dashboard_outlined), activeIcon: const Icon(Icons.dashboard, color: goldenYellow), label: loc.navDashboard),
                    BottomNavigationBarItem(icon: const Icon(Icons.inventory_2_outlined), activeIcon: const Icon(Icons.inventory_2, color: goldenYellow), label: loc.navProducts),
                    BottomNavigationBarItem(icon: const Icon(Icons.storefront_outlined), activeIcon: const Icon(Icons.storefront, color: goldenYellow), label: loc.navBusinessTools),
                    BottomNavigationBarItem(icon: const Icon(Icons.receipt_long_outlined), activeIcon: const Icon(Icons.receipt_long, color: goldenYellow), label: loc.navOrders),
                    BottomNavigationBarItem(icon: const Icon(Icons.person_outline), activeIcon: const Icon(Icons.person, color: goldenYellow), label: loc.navProfile),
                  ],
                ),
              ),
            );
          },
        );
      },
      branches: [
        // Tab 0: Seller Dashboard
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/seller/dashboard',
              builder: (context, state) => const SellerDashboard(),
              routes: [
                GoRoute(
                  path: 'studio',
                  builder: (context, state) => const CameraCaptureScreen(),
                  routes: [
                    GoRoute(path: 'enhance', builder: (context, state) => const ImageEnhanceScreen()),
                    GoRoute(path: 'voice', builder: (context, state) => const VoiceRecordScreen()),
                    GoRoute(path: 'pricing', builder: (context, state) => const PriceSuggestionScreen()),
                    GoRoute(path: 'preview', builder: (context, state) => const ListingPreviewScreen()),
                  ],
                ),
                GoRoute(path: 'tutorials', builder: (context, state) => const TutorialsHomeScreen()),
                GoRoute(path: 'financial-aid', builder: (context, state) => const FinancialAidHomeScreen()),
                GoRoute(path: 'leaderboard', builder: (context, state) => const LeaderboardScreen()),
              ],
            ),
          ],
        ),
        // Tab 1: Products
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/seller/products',
              builder: (context, state) => const MyProductsScreen(),
              routes: [
                GoRoute(
                  path: 'detail/:id',
                  builder: (context, state) => ProductDetailScreen(
                    title: state.pathParameters['id'] ?? 'Product Details',
                  ),
                ),
              ],
            ),
          ],
        ),
        // Tab 2: Business Tools (Khata, B2B Quotes, Demand Forecast, Authenticity QR)
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/seller/tools',
              builder: (context, state) => const BusinessToolsScreen(),
              routes: [
                GoRoute(path: 'khata', builder: (context, state) => const VoiceKhataScreen()),
                GoRoute(path: 'quotation', builder: (context, state) => const B2bQuotationScreen()),
                GoRoute(path: 'demand', builder: (context, state) => const DemandForecastScreen()),
                GoRoute(path: 'authenticity', builder: (context, state) => const AuthenticityQrScreen()),
              ],
            ),
          ],
        ),
        // Tab 3: Orders & B2B
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/seller/orders',
              builder: (context, state) => const OrdersListScreen(),
              routes: [
                GoRoute(
                  path: 'detail/:id',
                  builder: (context, state) => OrderDetailScreen(
                    orderId: state.pathParameters['id'],
                  ),
                ),
                GoRoute(
                  path: 'detail',
                  builder: (context, state) => const OrderDetailScreen(),
                ),
              ],
            ),
          ],
        ),
        // Tab 4: Profile & Master Credentials
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/seller/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),

    // --- BUYER APP SHELL (5 Dedicated Tabs) ---
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return Consumer(
          builder: (context, ref, child) {
            final selectedLang = ref.watch(selectedLanguageProvider);
            final loc = AppLoc(selectedLang);

            return Scaffold(
              body: navigationShell,
              bottomNavigationBar: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0D1B2A),
                  border: Border(top: BorderSide(color: indigoDeep.withValues(alpha: 0.3), width: 1)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: BottomNavigationBar(
                  currentIndex: navigationShell.currentIndex,
                  onTap: (index) => navigationShell.goBranch(index),
                  selectedItemColor: skyBlue,
                  unselectedItemColor: Colors.white54,
                  type: BottomNavigationBarType.fixed,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                  unselectedLabelStyle: const TextStyle(fontSize: 10),
                  items: [
                    BottomNavigationBarItem(icon: const Icon(Icons.home_outlined), activeIcon: const Icon(Icons.home, color: skyBlue), label: loc.navMarket),
                    BottomNavigationBarItem(icon: const Icon(Icons.explore_outlined), activeIcon: const Icon(Icons.explore, color: skyBlue), label: loc.navExplore),
                    BottomNavigationBarItem(icon: const Icon(Icons.shopping_cart_outlined), activeIcon: const Icon(Icons.shopping_cart, color: skyBlue), label: loc.navCart),
                    BottomNavigationBarItem(icon: const Icon(Icons.account_balance_outlined), activeIcon: const Icon(Icons.account_balance, color: skyBlue), label: loc.navHeritage),
                    BottomNavigationBarItem(icon: const Icon(Icons.person_outline), activeIcon: const Icon(Icons.person, color: skyBlue), label: loc.navProfile),
                  ],
                ),
              ),
            );
          },
        );
      },
      branches: [
        StatefulShellBranch(routes: [GoRoute(path: '/buyer/home', builder: (context, state) => const BuyerHomeScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/buyer/explore', builder: (context, state) => const ExploreScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/buyer/cart', builder: (context, state) => const CartScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/buyer/heritage', builder: (context, state) => const HeritageHomeScreen())]),
        StatefulShellBranch(routes: [GoRoute(path: '/buyer/profile', builder: (context, state) => const ProfileScreen())]),
      ],
    ),

    // --- COMMUNITY & ARTISAN COLLABORATION ROUTES ---
    GoRoute(
      path: '/community',
      builder: (context, state) => const CommunityFeedScreen(),
      routes: [
        GoRoute(
          path: 'project/:projectId',
          builder: (context, state) => GroupProjectDetailScreen(
            projectId: state.pathParameters['projectId'] ?? '',
          ),
        ),
        GoRoute(
          path: 'create-post',
          builder: (context, state) => const CreatePostScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/seller/community',
      builder: (context, state) => const CommunityFeedScreen(),
      routes: [
        GoRoute(
          path: 'project/:projectId',
          builder: (context, state) => GroupProjectDetailScreen(
            projectId: state.pathParameters['projectId'] ?? '',
          ),
        ),
        GoRoute(
          path: 'create-post',
          builder: (context, state) => const CreatePostScreen(),
        ),
      ],
    ),

    // --- SHARED / STANDALONE ROUTES ---
    GoRoute(
      path: '/chat',
      builder: (context, state) => const ConversationsScreen(),
      routes: [
        GoRoute(
          path: ':conversationId',
          builder: (context, state) => ChatScreen(
            conversationId: state.pathParameters['conversationId'] ?? 'conv_new',
          ),
        ),
      ],
    ),

    // Financial Aid & Schemes
    GoRoute(
      path: '/financial-aid',
      builder: (context, state) => const FinancialAidHomeScreen(),
    ),
    GoRoute(
      path: '/seller/financial-aid',
      builder: (context, state) => const FinancialAidHomeScreen(),
    ),

    // Leaderboard
    GoRoute(
      path: '/leaderboard',
      builder: (context, state) => const LeaderboardScreen(),
    ),
    GoRoute(
      path: '/seller/leaderboard',
      builder: (context, state) => const LeaderboardScreen(),
    ),

    // Direct Studio Routes
    GoRoute(
      path: '/seller/studio',
      builder: (context, state) => const CameraCaptureScreen(),
      routes: [
        GoRoute(path: 'enhance', builder: (context, state) => const ImageEnhanceScreen()),
        GoRoute(path: 'voice', builder: (context, state) => const VoiceRecordScreen()),
        GoRoute(path: 'pricing', builder: (context, state) => const PriceSuggestionScreen()),
        GoRoute(path: 'preview', builder: (context, state) => const ListingPreviewScreen()),
      ],
    ),

    // Direct Tools Routes
    GoRoute(
      path: '/seller/tools/khata',
      builder: (context, state) => const VoiceKhataScreen(),
    ),
    GoRoute(
      path: '/seller/tools/quotation',
      builder: (context, state) => const B2bQuotationScreen(),
    ),
    GoRoute(
      path: '/seller/tools/demand',
      builder: (context, state) => const DemandForecastScreen(),
    ),
    GoRoute(
      path: '/seller/tools/authenticity',
      builder: (context, state) => const AuthenticityQrScreen(),
    ),

    // Heritage Routes
    GoRoute(
      path: '/heritage',
      builder: (context, state) => const HeritageHomeScreen(),
      routes: [
        GoRoute(
          path: 'craft/:craftId',
          builder: (context, state) => CraftStoryScreen(
            craftId: state.pathParameters['craftId'],
          ),
        ),
      ],
    ),

    // Tutorials / Crafter Academy Routes
    GoRoute(
      path: '/tutorials',
      builder: (context, state) => const TutorialsHomeScreen(),
    ),
    GoRoute(
      path: '/seller/tutorials',
      builder: (context, state) => const TutorialsHomeScreen(),
    ),

    // Profile & Buyer Orders
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/seller/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
    GoRoute(
      path: '/buyer/orders',
      builder: (context, state) => const BuyerOrdersScreen(),
      routes: [
        GoRoute(
          path: 'tracking/:orderId',
          builder: (context, state) => const OrderTrackingScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/buyer/custom-order',
      builder: (context, state) => const CustomOrderScreen(),
      routes: [
        GoRoute(
          path: 'bids',
          builder: (context, state) => const CustomOrderBidsScreen(),
        ),
      ],
    ),
  ],
);
