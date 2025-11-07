// dashboard_page_complete.dart
import 'dart:convert';
import 'package:flutter/material.dart';

class DashboardPageComplete extends StatefulWidget {
  const DashboardPageComplete({Key? key}) : super(key: key);

  @override
  _DashboardPageCompleteState createState() => _DashboardPageCompleteState();
}

class _DashboardPageCompleteState extends State<DashboardPageComplete> {
  // Simulated JSON (you can replace this by decoding a real API response)
  final String _mockJson = '''
  {
    "profile": {
      "name": "Akshay Kumar",
      "role": "AC Technician / Electrician",
      "verified": false,
      "rating": 4.9,
      "rating_count": 5,
      "location": "35/08-PM Palem, Madhurawada, Visakhapatnam",
      "coins": 125,
      "avatar": "assets/images/user.jpg"
    },
    "stats": {
      "current_month": {"amount": 12000, "count": 5},
      "pending_orders": {"amount": 35000, "count": 15},
      "today_orders": {"amount": 5000, "count": 2},
      "missed_orders": {"amount": 15000, "count": 3}
    },
    "subscriptions": [],
    "earnings_by_months": [
      {"label":"Feb","amount":38000},
      {"label":"Mar","amount":12000},
      {"label":"Apr","amount":43000},
      {"label":"May","amount":63000},
      {"label":"Jun","amount":56000}
    ],
    "offers": [
      {"title":"20% OFF","subtitle":"On Plumbing Service Pack","cta":"Create","image":"assets/images/offer_man.png"},
      {"title":"15% OFF","subtitle":"On AC Service Pack","cta":"Create","image":"assets/images/offer_man.png"}
    ]
  }
  ''';

  late Map<String, dynamic> data;

  // UI state
  int bottomIndex = 0;
  // month index considered "current" (last one)
  int currentMonthIndex = 4;

  @override
  void initState() {
    super.initState();
    data = json.decode(_mockJson);
    // If you want to fetch real profile, integrate your existing API call here
    // callgetProfileAPI();
  }

  Color kGreen = const Color(0xFF25AC2C);
  Color kLightGreen = const Color(0xFFC8BB47);

  @override
  Widget build(BuildContext context) {
    final profile = data['profile'] as Map<String, dynamic>;
    final stats = data['stats'] as Map<String, dynamic>;
    final subscriptions = data['subscriptions'] as List;
    final offers = data['offers'] as List;
    final earnings = data['earnings_by_months'] as List;

    final size = MediaQuery.of(context).size;
    final horizontalPadding = 16.0;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      bottomNavigationBar: _buildBottomNav(),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Top gradient header card
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding, vertical: 14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [kLightGreen, kGreen],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(20),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        // Avatar + possible verified tick
                        Stack(
                          clipBehavior: Clip.none,
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundImage:
                              AssetImage(profile['avatar'] ?? 'assets/images/user.jpg'),
                            ),
                            // Verified green tick placed slightly below avatar
                            if (profile['verified'] == true)
                              Positioned(
                                bottom: -4,
                                left: 36,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                    size: 20,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 10),
                        // Name & role & rating (conditionally)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile['name'] ?? '',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                profile['role'] ?? '',
                                style: const TextStyle(
                                    color: Colors.white70, fontSize: 13),
                              ),
                              const SizedBox(height: 6),
                              if (profile['verified'] == true)
                                Row(
                                  children: [
                                    _buildStars(profile['rating'] ?? 0.0),
                                    const SizedBox(width: 6),
                                    Text(
                                      "${(profile['rating'] ?? 0).toString()}/${profile['rating_count'] ?? ''}",
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 12),
                                    )
                                  ],
                                ),
                            ],
                          ),
                        ),

                        // Pending badge or notification icon
                        Column(
                          children: [
                            // Notification icon in white circular background
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    const Icon(Icons.notifications_none, color: Colors.green),
                                    // small orange dot for unread (example)
                                    Positioned(
                                      right: -2,
                                      top: -2,
                                      child: Container(
                                        width: 8,
                                        height: 8,
                                        decoration: BoxDecoration(
                                          color: Colors.orange,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                onPressed: () {
                                  // open notifications
                                },
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Pending badge if not verified
                            if (profile['verified'] == false)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.red,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  "PENDING",
                                  style: TextStyle(color: Colors.white, fontSize: 10),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // Earnings card
                    Card(
                      elevation: 4,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            // left illustration
                            Image.asset(
                              'assets/images/coins.png',
                              width: size.width * 0.18,
                              height: size.width * 0.18,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // coins row
                                  Row(
                                    children: [
                                      const Text(
                                        "GB Coins",
                                        style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 6, vertical: 4),
                                        decoration: BoxDecoration(
                                          border: Border.all(color: Colors.orange),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.monetization_on,
                                                size: 16, color: Colors.orange),
                                            const SizedBox(width: 4),
                                            Text(
                                              "${profile['coins'] ?? 0}",
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w600),
                                            ),
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  const SizedBox(height: 8),
                                  Text(
                                    "₹ 75,000 / 120",
                                    style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87),
                                  ),
                                  const SizedBox(height: 10),
                                  SizedBox(
                                    width: 150,
                                    child: ElevatedButton(
                                      onPressed: () {},
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.orange,
                                        shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(20)),
                                      ),
                                      child: const Text("Total Earnings"),
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),
                    // Location + buttons
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.white),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            profile['location'] ?? '',
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down, color: Colors.white),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.calendar_today),
                            label: const Text("My job calendar"),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white, foregroundColor: kGreen),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {},
                            icon: const Icon(Icons.qr_code),
                            label: const Text("Show my QR code"),
                            style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white, foregroundColor: kGreen),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Stats grid - 2 columns
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _statusCard(
                        "₹ ${stats['current_month']['amount']}\n(${stats['current_month']['count']})",
                        "Current Month",
                        const Color(0xFFFF7DA7)),
                    _statusCard(
                        "₹ ${stats['pending_orders']['amount']}\n(${stats['pending_orders']['count']})",
                        "Pending Orders",
                        const Color(0xFF62D5F8)),
                    _statusCard(
                        "₹ ${stats['today_orders']['amount']}\n(${stats['today_orders']['count']})",
                        "Today Orders",
                        const Color(0xFF58C75E)),
                    _statusCard(
                        "₹ ${stats['missed_orders']['amount']}\n(${stats['missed_orders']['count']})",
                        "Missed Orders",
                        const Color(0xFFFF913C)),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Current Subscriptions header
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: const [
                    Text(
                      "Current Subscriptions",
                      style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    // See All text could be tappable
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Subscriptions area - either no active or list
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: subscriptions.isEmpty
                    ? _noActiveSubscriptionCard()
                    : _subscriptionsCard(subscriptions),
              ),

              const SizedBox(height: 18),

              // Statistics section (graph)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Statistics",
                        style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    // month selector pill
                    Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE9FCEB),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.chevron_left),
                            SizedBox(width: 8),
                            Text("June, 2025"),
                            SizedBox(width: 8),
                            Icon(Icons.chevron_right),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // simple horizontal bar chart
                    SizedBox(
                      height: 240,
                      child: _buildHorizontalBarChart(earnings, currentMonthIndex),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Offers horizontal cards
              Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: SizedBox(
                  height: 140,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: offers.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final offer = offers[index];
                      return _offerCard(
                        title: offer['title'],
                        subtitle: offer['subtitle'],
                        cta: offer['cta'],
                        image: offer['image'],
                        width: size.width * 0.85,
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Widgets - small reusable components ----------

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: bottomIndex,
      onTap: (v) => setState(() => bottomIndex = v),
      selectedItemColor: kGreen,
      unselectedItemColor: Colors.grey,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.local_shipping), label: 'Orders'),
        BottomNavigationBarItem(icon: Icon(Icons.report), label: 'Reports'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Account'),
      ],
      type: BottomNavigationBarType.fixed,
    );
  }

  Widget _statusCard(String amount, String title, Color bg) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            amount,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const Spacer(),
          Text(
            title,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          )
        ],
      ),
    );
  }

  Widget _noActiveSubscriptionCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: const [
                Icon(Icons.subscriptions, color: Colors.orange),
                SizedBox(width: 10),
                Text(
                  "No Active Subscription",
                  style: TextStyle(
                      color: Colors.red, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text("Please create your package"),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {},
                child: const Text("Create Package"),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _subscriptionsCard(List subs) {
    // Example: show cards for each subscription
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        child: Column(
          children: subs.map<Widget>((s) {
            // sample structure - adapt to your API's subscription fields
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(vertical: 4),
              title: Text(s['title'] ?? "Package"),
              subtitle: Text("Used ${s['used'] ?? 0}  |  Missed ${s['missed'] ?? 0}"),
              trailing: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("₹ ${s['price'] ?? 0}", style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.greenAccent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text("Active"),
                  )
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _offerCard({required String title, required String subtitle, required String cta, required String image, required double width}) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFFE3FFCB), Color(0xFFBFEF82)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.25), blurRadius: 6, offset: const Offset(0, 4))],
      ),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(subtitle),
                const Spacer(),
                OutlinedButton(
                  onPressed: () {},
                  child: Text(cta),
                  style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      side: const BorderSide(color: Colors.orange)),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // show hero image if available
          SizedBox(
            width: 80,
            child: Image.asset(image, fit: BoxFit.contain),
          )
        ],
      ),
    );
  }

  // Small star builder for rating display when verified
  Widget _buildStars(double rating) {
    final int full = rating.floor();
    final bool half = (rating - full) >= 0.5;
    List<Widget> stars = [];
    for (int i = 0; i < full; i++) {
      stars.add(const Icon(Icons.star, color: Colors.yellow, size: 14));
    }
    if (half) stars.add(const Icon(Icons.star_half, color: Colors.yellow, size: 14));
    while (stars.length < 5) {
      stars.add(const Icon(Icons.star_border, color: Colors.yellow, size: 14));
    }
    return Row(children: stars);
  }

  // Simple horizontally scrollable bar chart (no external lib)
  Widget _buildHorizontalBarChart(List earnings, int highlightedIndex) {
    // compute max
    double maxAmount = 0;
    for (var e in earnings) {
      final a = (e['amount'] as num).toDouble();
      if (a > maxAmount) maxAmount = a;
    }
    maxAmount = maxAmount == 0 ? 1 : maxAmount;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(earnings.length, (index) {
          final month = earnings[index];
          final amount = (month['amount'] as num).toDouble();
          final heightFactor = amount / maxAmount;
          final barHeight = 160 * heightFactor + 20; // min 20
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // amount label above bar
                Text("₹${(amount / 1000).round() * 1000 == amount ? amount.toInt() : amount.toInt()}",
                    style: const TextStyle(fontSize: 12)),
                const SizedBox(height: 8),
                // bar
                Container(
                  width: 36,
                  height: 160,
                  alignment: Alignment.bottomCenter,
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width: 36,
                    height: barHeight,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // month label and optional orange dot
                Column(
                  children: [
                    Text(month['label']),
                    const SizedBox(height: 4),
                    if (index == highlightedIndex)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: Colors.orange,
                          shape: BoxShape.circle,
                        ),
                      )
                    else
                      const SizedBox(height: 8),
                  ],
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
