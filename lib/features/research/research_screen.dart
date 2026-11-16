import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/widgets/common.dart';
import 'research_service.dart';

const List<String> researchTopics = [
  'fall armyworm integrated pest management',
  'post-harvest loss cereals storage',
  'cassava mosaic disease resistance',
  'late blight potato tomato forecasting',
  'solar drying fruit value addition',
  'soil health smallholder farming',
];

class ResearchScreen extends StatefulWidget {
  const ResearchScreen({super.key});

  @override
  State<ResearchScreen> createState() => _ResearchScreenState();
}

class _ResearchScreenState extends State<ResearchScreen> {
  final _controller = TextEditingController();
  Future<List<ResearchPaper>>? _future;
  String _lastQuery = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String query) {
    final q = query.trim();
    if (q.isEmpty) return;
    _controller.text = q;
    setState(() {
      _lastQuery = q;
      _future = context.read<ResearchService>().search(q);
    });
  }

  Future<void> _open(String? doi) async {
    if (doi == null) return;
    final uri = Uri.tryParse(doi);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agricultural Research Intelligence')),
      body: PageList(
        children: [
          TextField(
            controller: _controller,
            textInputAction: TextInputAction.search,
            onSubmitted: _search,
            decoration: InputDecoration(
              hintText: 'Search publications, e.g. "maize drought tolerance"',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.arrow_forward),
                onPressed: () => _search(_controller.text),
              ),
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final topic in researchTopics)
                ActionChip(label: Text(topic), onPressed: () => _search(topic)),
            ],
          ),
          if (_future == null)
            const EmptyState(
              icon: Icons.menu_book_outlined,
              message: 'Search live scientific literature (OpenAlex index) or pick a topic.',
            )
          else
            FutureBuilder<List<ResearchPaper>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return InfoBanner(
                    icon: Icons.cloud_off_outlined,
                    isWarning: true,
                    message: snapshot.error.toString(),
                  );
                }
                final papers = snapshot.data ?? const [];
                if (papers.isEmpty) {
                  return EmptyState(
                    icon: Icons.search_off,
                    message: 'No publications found for "$_lastQuery".',
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        '${papers.length} results for "$_lastQuery"',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ),
                    for (final paper in papers)
                      _PaperCard(paper: paper, onOpen: () => _open(paper.doi)),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _PaperCard extends StatelessWidget {
  const _PaperCard({required this.paper, required this.onOpen});

  final ResearchPaper paper;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final meta = [
      if (paper.authors.isNotEmpty) paper.authors.join(', '),
      if (paper.year != null) '${paper.year}',
      if (paper.venue != null) paper.venue!,
    ].join(' · ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(paper.title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            if (meta.isNotEmpty) Text(meta, style: theme.textTheme.bodySmall),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  Icons.format_quote_outlined,
                  size: 16,
                  color: theme.colorScheme.outline,
                ),
                const SizedBox(width: 4),
                Text(
                  '${paper.citations} citations',
                  style: theme.textTheme.labelSmall,
                ),
                const Spacer(),
                if (paper.doi != null)
                  TextButton.icon(
                    onPressed: onOpen,
                    icon: const Icon(Icons.open_in_new, size: 16),
                    label: const Text('Open'),
                  ),
              ],
            ),
            if (paper.abstractText.isNotEmpty)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text('Abstract'),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(paper.abstractText),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
