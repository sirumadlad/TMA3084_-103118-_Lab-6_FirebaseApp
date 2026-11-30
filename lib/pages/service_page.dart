import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../app_theme.dart';
import '../widgets/confirmation_dialog.dart';

class ServicePage extends StatefulWidget {
  const ServicePage({super.key});
  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  // Firebase path and service schema remain unchanged.
  final DatabaseReference serviceRef = FirebaseDatabase.instance.ref().child('services');
  final TextEditingController searchController = TextEditingController();
  String selectedFilter = 'All';
  bool gridView = true;

  final Map<String, IconData> iconOptions = const {
    'Car Rental': Icons.directions_car_filled_rounded,
    'Support': Icons.support_agent_rounded,
    'Pickup/Drop': Icons.location_on_rounded,
    'Payment': Icons.credit_card_rounded,
    'Other': Icons.widgets_rounded,
  };

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F8),
      body: SafeArea(
        child: StreamBuilder<DatabaseEvent>(
          stream: serviceRef.onValue,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _stateMessage(Icons.cloud_off_rounded, 'Connection problem', 'We could not load your services. Check your connection and try again.');
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator(color: teal));
            }
            final raw = snapshot.data?.snapshot.value;
            final items = <Map<String, String>>[];
            if (raw is Map) {
              for (final entry in raw.entries) {
                if (entry.value is Map) {
                  final value = Map<dynamic, dynamic>.from(entry.value as Map);
                  items.add({
                    'id': (value['id'] ?? entry.key).toString(),
                    'title': (value['title'] ?? '').toString(),
                    'subtitle': (value['subtitle'] ?? '').toString(),
                    'iconName': (value['iconName'] ?? 'Other').toString(),
                  });
                }
              }
            }
            final filtered = items.where((item) {
              final matchesFilter = selectedFilter == 'All' || item['iconName'] == selectedFilter;
              final query = searchController.text.trim().toLowerCase();
              final matchesSearch = query.isEmpty || item['title']!.toLowerCase().contains(query) || item['subtitle']!.toLowerCase().contains(query);
              return matchesFilter && matchesSearch;
            }).toList();

            return Column(
              children: [
                _topBar(),
                Expanded(
                  child: RefreshIndicator(
                    color: teal,
                    onRefresh: () async { await serviceRef.get(); },
                    child: CustomScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
                          sliver: SliverList(delegate: SliverChildListDelegate([
                            _hero(items.length),
                            const SizedBox(height: 20),
                            _metricRow(items),
                            const SizedBox(height: 26),
                            _sectionHeading(),
                            const SizedBox(height: 14),
                            _searchField(),
                            const SizedBox(height: 13),
                            _filters(),
                            const SizedBox(height: 18),
                            if (items.isEmpty)
                              _emptyState()
                            else if (filtered.isEmpty)
                              _noResults()
                            else
                              _serviceCollection(filtered),
                          ])),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        backgroundColor: teal,
        foregroundColor: Colors.white,
        elevation: 5,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New service', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
  }

  Widget _topBar() => Padding(
    padding: const EdgeInsets.fromLTRB(14, 8, 18, 8),
    child: Row(children: [
      IconButton(onPressed: () => Navigator.maybePop(context), icon: const Icon(Icons.arrow_back_rounded, color: ink)),
      const SizedBox(width: 4),
      const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Nexa workspace', style: TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: -.4)),
        SizedBox(height: 2), Text('SERVICE CONTROL CENTRE', style: TextStyle(color: Color(0xFF82939C), fontSize: 9, letterSpacing: 1.6, fontWeight: FontWeight.w800)),
      ])),
      IconButton(
        tooltip: 'Log out',
        style: IconButton.styleFrom(backgroundColor: const Color(0xFFFFEEEE), foregroundColor: const Color(0xFFD94B4B)),
        onPressed: _confirmLogout,
        icon: const Icon(Icons.logout_rounded),
      ),
    ]),
  );

  Widget _hero(int count) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF17384A), Color(0xFF0D7774)]),
      borderRadius: BorderRadius.circular(25),
      boxShadow: [BoxShadow(color: const Color(0xFF123C48).withOpacity(.18), blurRadius: 18, offset: const Offset(0, 9))],
    ),
    child: Stack(children: [
      Positioned(right: -12, top: -24, child: Icon(Icons.dashboard_customize_rounded, size: 132, color: Colors.white.withOpacity(.07))),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), decoration: BoxDecoration(color: Colors.white.withOpacity(.13), borderRadius: BorderRadius.circular(30)), child: const Text('YOUR BUSINESS, ORGANIZED', style: TextStyle(color: Color(0xFFB8E6DE), fontSize: 9, letterSpacing: 1.5, fontWeight: FontWeight.w900))),
        const SizedBox(height: 17),
        const Text('Manage every\nservice in one place.', style: TextStyle(color: Colors.white, fontSize: 25, height: 1.12, fontWeight: FontWeight.w900, letterSpacing: -.6)),
        const SizedBox(height: 9),
        Text('Create, update and organize what you offer.', style: TextStyle(color: Colors.white.withOpacity(.75), fontSize: 12)),
        const SizedBox(height: 20),
        Row(children: [
          const Icon(Icons.check_circle_rounded, color: Color(0xFF9CE2D5), size: 16),
          const SizedBox(width: 7),
          Text('$count ${count == 1 ? 'service' : 'services'} in your catalogue', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
          const Spacer(),
          TextButton.icon(onPressed: () => _openForm(), style: TextButton.styleFrom(foregroundColor: ink, backgroundColor: const Color(0xFFC5F1E8), padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))), icon: const Icon(Icons.add, size: 17), label: const Text('Create', style: TextStyle(fontWeight: FontWeight.w900))),
        ]),
      ]),
    ]),
  );

  Widget _metricRow(List<Map<String, String>> items) {
    final count = items.length;
    final categoryCount = items.map((item) => item['iconName']).toSet().length;
    return Row(children: [
    Expanded(child: _metricCard(Icons.inventory_2_outlined, 'TOTAL LISTED', '$count', const Color(0xFFE4F4F1), teal)),
    const SizedBox(width: 11),
    Expanded(child: _metricCard(Icons.category_outlined, 'CATEGORIES', '$categoryCount', const Color(0xFFEBEDFC), const Color(0xFF6669C9))),
    const SizedBox(width: 11),
    Expanded(child: _metricCard(Icons.cloud_done_outlined, 'SYNC STATUS', 'Live', const Color(0xFFFFF2E5), const Color(0xFFD58A35))),
  ]);
  }


  Widget _metricCard(IconData icon, String label, String value, Color bg, Color accent) => Container(
    padding: const EdgeInsets.fromLTRB(12, 13, 10, 13),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17), border: Border.all(color: const Color(0xFFE8EEF0))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 30, height: 30, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: accent, size: 17)),
      const SizedBox(height: 11),
      Text(value, style: const TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.w900)),
      const SizedBox(height: 2),
      FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(label, style: const TextStyle(color: Color(0xFF82939C), fontSize: 8, letterSpacing: .8, fontWeight: FontWeight.w800))),
    ]),
  );

  Widget _sectionHeading() => Row(children: [
    const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Your services', style: TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.w900, letterSpacing: -.4)),
      SizedBox(height: 3), Text('Browse and manage your offerings', style: TextStyle(color: Color(0xFF82939C), fontSize: 11)),
    ])),
    IconButton(onPressed: () => setState(() => gridView = !gridView), tooltip: gridView ? 'Switch to list view' : 'Switch to grid view', style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: ink), icon: Icon(gridView ? Icons.view_list_rounded : Icons.grid_view_rounded)),
  ]);

  Widget _searchField() => TextField(
    controller: searchController,
    onChanged: (_) => setState(() {}),
    decoration: InputDecoration(
      hintText: 'Search service name or description',
      prefixIcon: const Icon(Icons.search_rounded),
      suffixIcon: searchController.text.isEmpty ? null : IconButton(onPressed: () { searchController.clear(); setState(() {}); }, icon: const Icon(Icons.close_rounded)),
      filled: true, fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 15),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFFE5ECEF))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFFE5ECEF))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: teal, width: 1.4)),
    ),
  );

  Widget _filters() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(children: ['All', ...iconOptions.keys].map((filter) {
      final active = selectedFilter == filter;
      return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(
        label: Text(filter), selected: active,
        onSelected: (_) => setState(() => selectedFilter = filter),
        backgroundColor: Colors.white, selectedColor: ink,
        labelStyle: TextStyle(color: active ? Colors.white : const Color(0xFF657983), fontSize: 11, fontWeight: FontWeight.w700),
        side: BorderSide(color: active ? ink : const Color(0xFFE3EAED)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
      ));
    }).toList()),
  );

  Widget _serviceCollection(List<Map<String, String>> items) {
    return LayoutBuilder(builder: (context, constraints) {
      final useGrid = gridView && constraints.maxWidth > 500;
      if (useGrid) {
        final columns = constraints.maxWidth > 850 ? 3 : 2;
        return GridView.builder(
          shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: columns, crossAxisSpacing: 12, mainAxisSpacing: 12, mainAxisExtent: 190),
          itemCount: items.length,
          itemBuilder: (context, index) => _serviceTile(items[index], compact: true),
        );
      }
      return Column(children: items.map((item) => Padding(padding: const EdgeInsets.only(bottom: 11), child: _serviceTile(item))).toList());
    });
  }

  Widget _serviceTile(Map<String, String> item, {bool compact = false}) {
    final iconName = item['iconName']!;
    final icon = iconOptions[iconName] ?? Icons.widgets_rounded;
    final title = item['title']!;
    final subtitle = item['subtitle']!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(19), border: Border.all(color: const Color(0xFFE6ECEF)), boxShadow: [BoxShadow(color: ink.withOpacity(.025), blurRadius: 12, offset: const Offset(0, 4))]),
      child: compact
        ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [_iconBadge(icon), const Spacer(), _actionMenu(item)]),
            const Spacer(), Text(title.isEmpty ? 'Untitled service' : title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: ink, fontSize: 15, fontWeight: FontWeight.w900)),
            const SizedBox(height: 5), Text(subtitle.isEmpty ? 'No description provided' : subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF82939C), fontSize: 11, height: 1.4)),
            const SizedBox(height: 12), _categoryPill(iconName),
          ])
        : Row(children: [
            _iconBadge(icon),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title.isEmpty ? 'Untitled service' : title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: ink, fontSize: 14, fontWeight: FontWeight.w900)),
              const SizedBox(height: 5), Text(subtitle.isEmpty ? 'No description provided' : subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF82939C), fontSize: 11, height: 1.4)),
              const SizedBox(height: 8), _categoryPill(iconName),
            ])),
            _actionMenu(item),
          ]),
    );
  }

  Widget _iconBadge(IconData icon) => Container(width: 52, height: 52, decoration: BoxDecoration(color: const Color(0xFFE2F4F1), borderRadius: BorderRadius.circular(16)), child: Icon(icon, color: teal, size: 25));

  Widget _categoryPill(String label) => Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: const Color(0xFFF1F5F6), borderRadius: BorderRadius.circular(30)), child: Text(label.toUpperCase(), style: const TextStyle(color: Color(0xFF71858E), fontSize: 8, letterSpacing: .8, fontWeight: FontWeight.w800)));

  Widget _actionMenu(Map<String, String> item) => PopupMenuButton<String>(
    tooltip: 'Manage service', icon: const Icon(Icons.more_horiz_rounded, color: Color(0xFF82939C)),
    onSelected: (value) {
      if (value == 'edit') _openForm(item: item);
      if (value == 'delete') _confirmDelete(item['id']!, item['title']!);
    },
    itemBuilder: (_) => const [
      PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit_outlined, size: 18), SizedBox(width: 10), Text('Edit details')])),
      PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 18), SizedBox(width: 10), Text('Delete service', style: TextStyle(color: Colors.redAccent))])),
    ],
  );

  Widget _emptyState() => Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 35), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE6ECEF))), child: Column(children: [
    Container(width: 68, height: 68, decoration: BoxDecoration(color: const Color(0xFFE2F4F1), borderRadius: BorderRadius.circular(22)), child: const Icon(Icons.add_business_rounded, color: teal, size: 31)),
    const SizedBox(height: 16), const Text('Start building your catalogue', style: TextStyle(color: ink, fontSize: 16, fontWeight: FontWeight.w900)),
    const SizedBox(height: 7), const Text('Add your first service and it will appear here for easy management.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF82939C), fontSize: 12, height: 1.5)),
    const SizedBox(height: 17), ElevatedButton.icon(onPressed: () => _openForm(), icon: const Icon(Icons.add), label: const Text('Add first service'), style: ElevatedButton.styleFrom(backgroundColor: teal, foregroundColor: Colors.white)),
  ]));

  Widget _noResults() => Padding(padding: const EdgeInsets.symmetric(vertical: 35), child: Column(children: [const Icon(Icons.search_off_rounded, size: 38, color: Color(0xFF9AAAB1)), const SizedBox(height: 10), const Text('No matching services', style: TextStyle(color: ink, fontWeight: FontWeight.w800)), const SizedBox(height: 4), const Text('Try another search or category.', style: TextStyle(color: Color(0xFF82939C), fontSize: 12))]));

  Widget _stateMessage(IconData icon, String title, String subtitle) => Center(child: Padding(padding: const EdgeInsets.all(30), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(icon, color: teal, size: 46), const SizedBox(height: 14), Text(title, style: const TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 18)), const SizedBox(height: 7), Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF82939C)))])));

  Future<void> _confirmLogout() async {
    final confirmed = await confirmAction(context,
      title: 'Log out of Nexa?',
      message: 'You will be signed out and returned to the welcome screen.',
      confirmLabel: 'Log out',
      destructive: true,
    );
    if (confirmed) {
      await FirebaseAuth.instance.signOut();
      if (mounted) Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    }
  }

  Future<void> _openForm({Map<String, String>? item}) async {
    final result = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => ServiceFormPage(
      serviceRef: serviceRef,
      iconOptions: iconOptions,
      existing: item,
    )));
    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(item == null ? 'Service created successfully.' : 'Service changes saved.')));
    }
  }

  Future<void> _confirmDelete(String id, String title) async {
    final confirmed = await confirmAction(context,
      title: 'Delete this service?',
      message: '“$title” will be permanently removed from your catalogue. This action cannot be undone.',
      confirmLabel: 'Delete service',
      destructive: true,
    );
    if (confirmed) {
      try {
        await serviceRef.child(id).remove();
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Service deleted.')));
      } catch (_) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Unable to delete service. Please try again.')));
      }
    }
  }

}

class ServiceFormPage extends StatefulWidget {
  const ServiceFormPage({super.key, required this.serviceRef, required this.iconOptions, this.existing});
  final DatabaseReference serviceRef;
  final Map<String, IconData> iconOptions;
  final Map<String, String>? existing;

  @override
  State<ServiceFormPage> createState() => _ServiceFormPageState();
}

class _ServiceFormPageState extends State<ServiceFormPage> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController titleController;
  late final TextEditingController subtitleController;
  late String selectedIconName;
  bool saving = false;
  bool get isEditing => widget.existing != null;
  String _initialTitle = '';
  String _initialSubtitle = '';
  late String _initialIconName;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.existing?['title'] ?? '');
    subtitleController = TextEditingController(text: widget.existing?['subtitle'] ?? '');
    final savedIcon = widget.existing?['iconName'];
    selectedIconName = widget.iconOptions.containsKey(savedIcon) ? savedIcon! : 'Car Rental';
    _initialTitle = titleController.text;
    _initialSubtitle = subtitleController.text;
    _initialIconName = selectedIconName;
  }

  @override
  void dispose() {
    titleController.dispose();
    subtitleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accentIcon = widget.iconOptions[selectedIconName] ?? Icons.widgets_rounded;
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F8),
      appBar: AppBar(backgroundColor: const Color(0xFFF3F6F8), elevation: 0, leading: IconButton(onPressed: saving ? null : _attemptClose, icon: const Icon(Icons.arrow_back_rounded, color: ink)), title: Text(isEditing ? 'Edit service' : 'Create service', style: const TextStyle(color: ink, fontWeight: FontWeight.w900, fontSize: 18))),
      body: SafeArea(child: Form(key: formKey, child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 30), children: [
        Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF17384A), Color(0xFF0D7774)]), borderRadius: BorderRadius.circular(23)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 64, height: 64, decoration: BoxDecoration(color: Colors.white.withOpacity(.15), borderRadius: BorderRadius.circular(19)), child: Icon(accentIcon, color: Colors.white, size: 32)),
          const SizedBox(height: 18), Text(isEditing ? 'Refine your offering' : 'Add something new', style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w900)),
          const SizedBox(height: 6), Text('Your service details will be visible in your catalogue.', style: TextStyle(color: Colors.white.withOpacity(.76), fontSize: 12, height: 1.4)),
        ])),
        const SizedBox(height: 25),
        const Text('SERVICE INFORMATION', style: TextStyle(color: Color(0xFF82939C), fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        _fieldCard(child: TextFormField(controller: titleController, textCapitalization: TextCapitalization.sentences, decoration: const InputDecoration(labelText: 'Service name', hintText: 'e.g. Airport transfer', prefixIcon: Icon(Icons.short_text_rounded), border: InputBorder.none), validator: (value) => value == null || value.trim().isEmpty ? 'Please enter a service name.' : null)),
        const SizedBox(height: 12),
        _fieldCard(child: TextFormField(controller: subtitleController, textCapitalization: TextCapitalization.sentences, minLines: 3, maxLines: 4, decoration: const InputDecoration(labelText: 'Short description', hintText: 'Tell customers what this service includes...', prefixIcon: Icon(Icons.notes_rounded), alignLabelWithHint: true, border: InputBorder.none), validator: (value) => value == null || value.trim().isEmpty ? 'Please add a short description.' : null)),
        const SizedBox(height: 22),
        const Text('CHOOSE AN ICON', style: TextStyle(color: Color(0xFF82939C), fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w900)),
        const SizedBox(height: 12),
        Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE5ECEF))), child: Wrap(spacing: 10, runSpacing: 10, children: widget.iconOptions.entries.map((entry) {
          final selected = selectedIconName == entry.key;
          return InkWell(onTap: () => setState(() => selectedIconName = entry.key), borderRadius: BorderRadius.circular(13), child: Container(width: 88, padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6), decoration: BoxDecoration(color: selected ? const Color(0xFFE1F4F0) : const Color(0xFFF5F7F8), borderRadius: BorderRadius.circular(13), border: Border.all(color: selected ? teal : const Color(0xFFE8EEF0), width: selected ? 1.4 : 1)), child: Column(children: [Icon(entry.value, color: selected ? teal : const Color(0xFF80929A), size: 22), const SizedBox(height: 7), Text(entry.key, textAlign: TextAlign.center, style: TextStyle(color: selected ? teal : const Color(0xFF71818A), fontSize: 9, fontWeight: FontWeight.w800))])));
        }).toList())),
        const SizedBox(height: 28),
        SizedBox(height: 54, child: ElevatedButton.icon(onPressed: saving ? null : _save, icon: saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Icon(isEditing ? Icons.check_rounded : Icons.add_rounded), label: Text(saving ? 'Saving...' : isEditing ? 'Save changes' : 'Create service'), style: ElevatedButton.styleFrom(backgroundColor: teal, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), textStyle: const TextStyle(fontWeight: FontWeight.w900)))),
        const SizedBox(height: 10),
        Center(child: TextButton(onPressed: saving ? null : _attemptClose, child: const Text('Cancel', style: TextStyle(color: Color(0xFF71818A), fontWeight: FontWeight.w700)))),
      ]))),
    );
  }

  Future<void> _attemptClose() async {
    final hasChanges = titleController.text != _initialTitle ||
        subtitleController.text != _initialSubtitle || selectedIconName != _initialIconName;
    if (!hasChanges) {
      Navigator.pop(context, false);
      return;
    }
    final discard = await confirmAction(context,
      title: 'Discard your changes?',
      message: 'Your unsaved service information will be lost.',
      confirmLabel: 'Discard changes',
      destructive: true,
    );
    if (discard && mounted) Navigator.pop(context, false);
  }

  Widget _fieldCard({required Widget child}) => Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE5ECEF))), child: child);

  Future<void> _save() async {
    if (!formKey.currentState!.validate()) return;
    final confirmed = await confirmAction(context,
      title: isEditing ? 'Save service changes?' : 'Create this service?',
      message: isEditing
          ? 'The updated details will replace the current service information.'
          : 'This service will be added to your catalogue.',
      confirmLabel: isEditing ? 'Save changes' : 'Create service',
    );
    if (!confirmed || !mounted) return;
    setState(() => saving = true);
    final id = widget.existing?['id'] ?? DateTime.now().millisecondsSinceEpoch.toString();
    final data = {'id': id, 'title': titleController.text.trim(), 'subtitle': subtitleController.text.trim(), 'iconName': selectedIconName};
    try {
      await widget.serviceRef.child(id).set(data);
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() => saving = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not save service. Please try again.')));
      }
    }
  }
}
