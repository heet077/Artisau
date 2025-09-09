import 'package:aartisau/utils/common_widgets/custom_toggle_button.dart';
import 'package:flutter/material.dart';

class NotificationPermissionPage extends StatefulWidget {
  const NotificationPermissionPage({Key? key}) : super(key: key);

  @override
  State<NotificationPermissionPage> createState() =>
      _NotificationPermissionPageState();
}

class _NotificationPermissionPageState
    extends State<NotificationPermissionPage> {
  // Notification states
  bool generalNotification = true;
  bool sound = false;
  bool vibrate = true;

  // System & services update states
  bool appUpdates = false;
  bool billReminder = true;
  bool promotion = true;
  bool discountAvailable = false;
  bool paymentRequest = false;

  // Others states
  bool newServiceAvailable = false;
  bool newTipsAvailable = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF2F2F7),
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: const BoxDecoration(
            color: Color(0xFF6C6C70),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.white,
              size: 18,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            // Common Section
            _buildSectionTitle('Common'),
            const SizedBox(height: 16),
            _buildNotificationCard([
              _buildNotificationItem(
                  'General Notification', generalNotification, (value) {
                setState(() {
                  generalNotification = value;
                });
              }),
              _buildNotificationItem('Sound', sound, (value) {
                setState(() {
                  sound = value;
                });
              }),
              _buildNotificationItem('Vibrate', vibrate, (value) {
                setState(() {
                  vibrate = value;
                });
              }),
            ]),

            const SizedBox(height: 32),

            // System & services update Section
            _buildSectionTitle('System & services update'),
            const SizedBox(height: 16),
            _buildNotificationCard([
              _buildNotificationItem('App updates', appUpdates, (value) {
                setState(() {
                  appUpdates = value;
                });
              }),
              _buildNotificationItem('Bill Reminder', billReminder, (value) {
                setState(() {
                  billReminder = value;
                });
              }),
              _buildNotificationItem('Promotion', promotion, (value) {
                setState(() {
                  promotion = value;
                });
              }),
              _buildNotificationItem('Discount Available', discountAvailable,
                  (value) {
                setState(() {
                  discountAvailable = value;
                });
              }),
              _buildNotificationItem('Payment Request', paymentRequest,
                  (value) {
                setState(() {
                  paymentRequest = value;
                });
              }),
            ]),

            const SizedBox(height: 32),

            // Others Section
            _buildSectionTitle('Others'),
            const SizedBox(height: 16),
            _buildNotificationCard([
              _buildNotificationItem(
                  'New Service Available', newServiceAvailable, (value) {
                setState(() {
                  newServiceAvailable = value;
                });
              }),
              _buildNotificationItem('New Tips Available', newTipsAvailable,
                  (value) {
                setState(() {
                  newTipsAvailable = value;
                });
              }),
            ]),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _buildNotificationCard(List<Widget> children) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildNotificationItem(
      String title, bool value, ValueChanged<bool> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFE5E5EA),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
          ),
          CustomToggleButton(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF007AFF),
            inactiveColor: const Color(0xFFE5E5EA),
          ),
        ],
      ),
    );
  }
}
