import 'package:material_ui/material_ui.dart';

import '../models/marketplace_models.dart';
import '../providers/marketplace_controller.dart';
import '../utils/formatters.dart';

class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key, required this.controller});

  final MarketplaceController controller;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Pickup Requests'),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Buyer (${controller.buyerRequests.length})'),
              Tab(text: 'Seller Inbox (${controller.sellerRequests.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _RequestList(
              requests: controller.buyerRequests,
              isSellerInbox: false,
              controller: controller,
            ),
            _RequestList(
              requests: controller.sellerRequests,
              isSellerInbox: true,
              controller: controller,
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestList extends StatelessWidget {
  const _RequestList({
    required this.requests,
    required this.isSellerInbox,
    required this.controller,
  });

  final List<PickupRequest> requests;
  final bool isSellerInbox;
  final MarketplaceController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (requests.isEmpty) {
      return Center(
        child: Text(
          isSellerInbox ? 'No incoming seller requests.' : 'No pickup requests sent yet.',
          style: theme.textTheme.bodyMedium,
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final req = requests[index];
        final isAccepted = req.status == RequestStatus.accepted;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        req.listingTitle,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Chip(
                      label: Text(statusLabel(req.status)),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${isSellerInbox ? 'From ${req.buyerAlias}' : 'Seller ${req.sellerAlias}'} • Offer ${formatInr(req.offeredPriceInr)}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text('Window: ${req.preferredWindow}', style: theme.textTheme.bodySmall),
                if (req.note.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text('"${req.note}"', style: theme.textTheme.bodyMedium),
                ],
                if (isAccepted) ...[
                  const Divider(height: 20),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Safe Meetup Unlocked (Relay Code: ${req.relayCode})',
                          style: theme.textTheme.labelLarge?.copyWith(color: Colors.green.shade800),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Zone: ${req.safeMeetupZone}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: [
                    if (isSellerInbox && req.status == RequestStatus.pending) ...[
                      FilledButton.tonal(
                        onPressed: () => controller.updateRequestStatus(req.id, RequestStatus.accepted),
                        child: const Text('Accept'),
                      ),
                      OutlinedButton(
                        onPressed: () => controller.updateRequestStatus(req.id, RequestStatus.declined),
                        child: const Text('Decline'),
                      ),
                    ],
                    if (!isSellerInbox && req.status == RequestStatus.pending)
                      OutlinedButton(
                        onPressed: () => controller.updateRequestStatus(req.id, RequestStatus.cancelled),
                        child: const Text('Cancel Request'),
                      ),
                    if (isAccepted)
                      FilledButton.tonal(
                        onPressed: () => controller.updateRequestStatus(req.id, RequestStatus.completed),
                        child: const Text('Mark Picked Up'),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
