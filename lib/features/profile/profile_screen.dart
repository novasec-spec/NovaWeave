import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../community/community_store.dart';
import '../../core/widgets/common.dart';
import '../learn/learn_store.dart';
import '../marketplace/marketplace_store.dart';
import 'profile_store.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _regionCtrl;
  late String _role;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileStore>();
    _nameCtrl = TextEditingController(text: profile.name);
    _regionCtrl = TextEditingController(text: profile.region);
    _role = profile.role;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _regionCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await context.read<ProfileStore>().save(
      name: _nameCtrl.text,
      role: _role,
      region: _regionCtrl.text,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Profile saved')));
  }

  Future<void> _reset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset NovaWeave data?'),
        content: const Text(
          'This removes your profile, posts, listings and lesson progress from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    await context.read<ProfileStore>().resetAll();
    if (!mounted) return;
    // Reload every store so the UI matches what was cleared.
    await context.read<CommunityStore>().load();
    if (!mounted) return;
    await context.read<MarketplaceStore>().load();
    if (!mounted) return;
    await context.read<LearnStore>().load();
    if (!mounted) return;

    _nameCtrl.clear();
    _regionCtrl.clear();
    setState(() => _role = userRoles.first);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Local data cleared')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: PageList(
        children: [
          SectionCard(
            title: 'Your profile',
            icon: Icons.person_outline,
            child: Column(
              children: [
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _role,
                  decoration: const InputDecoration(labelText: 'I am a…'),
                  items: [
                    for (final r in userRoles)
                      DropdownMenuItem(value: r, child: Text(r)),
                  ],
                  onChanged: (r) {
                    if (r != null) setState(() => _role = r);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _regionCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Region / country',
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save profile'),
                  ),
                ),
              ],
            ),
          ),
          SectionCard(
            title: 'Privacy & data',
            icon: Icons.lock_outline,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Profile, community posts, listings and progress are stored only on this '
                  'device. Research searches go to the public OpenAlex index.',
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _reset,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Reset local data'),
                ),
              ],
            ),
          ),
          const SectionCard(
            title: 'About NovaWeave',
            icon: Icons.eco_outlined,
            child: Text(
              'NovaWeave is an intelligent agricultural ecosystem: crop protection, '
              'food loss prevention, research intelligence, a community, value addition, '
              'a marketplace and AgriLearn. Version 1.0.0.',
            ),
          ),
        ],
      ),
    );
  }
}
