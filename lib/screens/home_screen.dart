import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/task_model.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/quote_banner.dart';
import '../widgets/section_header.dart';
import '../widgets/task_card.dart';
import 'task_form_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchFocus = FocusNode();
  final _searchController = TextEditingController();
  bool _searching = false;
  String _query = '';

  @override
  void dispose() {
    _searchFocus.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() {
      _searching = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _searchFocus.requestFocus();
    });
  }

  void _closeSearch() {
    setState(() {
      _searching = false;
      _query = '';
      _searchController.clear();
    });
    _searchFocus.unfocus();
  }

  List<TaskModel> _filterTasks(List<TaskModel> tasks) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return tasks;
    return tasks.where((t) {
      return t.title.toLowerCase().contains(q) ||
          t.description.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final displayUsername = user?.email ?? 'You';
    final tasksAsync = ref.watch(taskListStreamProvider);
    final tasks = tasksAsync.value ?? [];
    final visible = _filterTasks(tasks);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6FA),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const TaskFormScreen()),
          );
        },
        backgroundColor: AppColors.primaryPurple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add task'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _HomeHeader(
                ref: ref,
                displayUsername: displayUsername,
                searching: _searching,
                searchController: _searchController,
                searchFocus: _searchFocus,
                onSearchTap: _openSearch,
                onSearchChanged: (v) => setState(() => _query = v),
                onSearchClose: _closeSearch,
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 16),
                  const QuoteBanner(),
                  const SizedBox(height: 28),
                  const SectionHeader(title: 'Your tasks'),
                  if (tasksAsync.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (tasksAsync.hasError)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: Text('Error loading tasks')),
                    )
                  else ...[
                    if (_query.trim().isNotEmpty && visible.isEmpty && tasks.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          'No tasks match “${_query.trim()}”.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                        ),
                      ),
                    if (tasks.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 24),
                        child: Text(
                          'No tasks yet — tap Add task to create one.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                        ),
                      ),
                    ...visible.map(
                      (t) => TaskCard(
                        task: t,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => TaskFormScreen(existing: t),
                            ),
                          );
                        },
                        onToggle: () {
                          ref.read(taskServiceProvider).toggleComplete(t.id, t.isCompleted);
                        },
                        onDelete: () {
                          ref.read(taskServiceProvider).deleteTask(t.id);
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 100),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.ref,
    required this.displayUsername,
    required this.searching,
    required this.searchController,
    required this.searchFocus,
    required this.onSearchTap,
    required this.onSearchChanged,
    required this.onSearchClose,
  });

  final WidgetRef ref;
  final String? displayUsername;
  final bool searching;
  final TextEditingController searchController;
  final FocusNode searchFocus;
  final VoidCallback onSearchTap;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 12, 8),
      child: searching
          ? Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchController,
                    focusNode: searchFocus,
                    onChanged: onSearchChanged,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: 'Search tasks…',
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.primaryPurple,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide(
                          color: AppColors.primaryPurple.withValues(
                            alpha: 0.25,
                          ),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide(
                          color: AppColors.primaryPurple.withValues(alpha: 0.2),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: const BorderSide(
                          color: AppColors.primaryPurple,
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onSearchClose,
                  icon: const Icon(Icons.close_rounded),
                  style: IconButton.styleFrom(
                    foregroundColor: AppColors.textDark,
                    backgroundColor: AppColors.mint.withValues(alpha: 0.6),
                  ),
                ),
              ],
            )
          : Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.skyBlue,
                  child: Text(
                    _HomeHeader._avatarLetter(displayUsername),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _HomeHeader._welcomeLine(displayUsername),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.2,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onSearchTap,
                  icon: const Icon(Icons.search_rounded),
                  style: IconButton.styleFrom(
                    foregroundColor: AppColors.textDark,
                    side: BorderSide(
                      color: AppColors.primaryPurple.withValues(alpha: 0.25),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded),
                  onSelected: (v) async {
                    if (v == 'logout') {
                      await ref.read(authServiceProvider).signOut();
                      if (!context.mounted) return;
                      // Auth state change will rebuild main.dart and switch home to LoginScreen
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    }
                  },
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'logout', child: Text('Log out')),
                  ],
                ),
              ],
            ),
    );
  }

  static String _avatarLetter(String? username) {
    if (username == null || username.isEmpty) return 'Y';
    return username.trim()[0].toUpperCase();
  }

  static String _welcomeLine(String? username) {
    final t = username?.trim();
    if (t != null && t.isNotEmpty) {
      final pretty = t[0].toUpperCase() + t.substring(1);
      return 'Welcome 👋\n$pretty';
    }
    return 'Welcome';
  }
}
