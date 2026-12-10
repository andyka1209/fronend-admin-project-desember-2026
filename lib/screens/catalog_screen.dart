import 'package:material_ui/material_ui.dart';

import '../shared/swimease_ui.dart';
import 'categories_screen.dart';
import 'schedules_screen.dart';
import 'tickets_screen.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.of(context).canPop();
    return DefaultTabController(
      length: 3,
      child: DecoratedBox(
        decoration: const BoxDecoration(gradient: AppColors.pageGradient),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            leadingWidth: canPop ? 68 : null,
            leading: canPop
                ? Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Center(
                      child: AppRoundButton(
                        icon: Icons.arrow_back_rounded,
                        tooltip: 'Back',
                        onPressed: () => Navigator.maybePop(context),
                      ),
                    ),
                  )
                : null,
            title: const Text('Catalog'),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(68),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppColors.softShadow,
                  ),
                  child: const TabBar(
                    tabs: [
                      Tab(text: 'Categories'),
                      Tab(text: 'Tickets'),
                      Tab(text: 'Schedules'),
                    ],
                  ),
                ),
              ),
            ),
          ),
          body: const TabBarView(
            children: [CategoriesTab(), TicketsTab(), SchedulesTab()],
          ),
        ),
      ),
    );
  }
}
