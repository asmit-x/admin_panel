import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Appointments extends StatefulWidget {
  const Appointments({super.key});

  @override
  State<Appointments> createState() => _AppointmentsState();
}

class _AppointmentsState extends State<Appointments> {
  final supabase = Supabase.instance.client;

  List appointments = [];
  List filteredAppointments = [];
  bool isLoading = true;

  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchAppointments();
  }

  Future<void> fetchAppointments() async {
    try {
      final data = await supabase.from('appointments').select('''
            id,
            consultation_type,
            status,
            scheduled_at,
            patient:user_profiles!appointments_patient_id_fkey(
              full_name,
              email
            ),
            doctors(
              specialty,
              user_profiles!doctors_user_id_fkey(
                full_name
              )
            )
          ''');

      setState(() {
        appointments = data;
        filteredAppointments = data;
        isLoading = false;
      });
    } catch (e) {
      print("Error: $e");
      setState(() => isLoading = false);
    }
  }

  void searchAppointments(String query) {
    final results = appointments.where((a) {
      final patient = a['patient'];
      final doctor = a['doctors'];
      final doctorUser = doctor?['user_profiles'];

      final patientName = patient?['full_name']?.toString().toLowerCase() ?? '';
      final patientEmail = patient?['email']?.toString().toLowerCase() ?? '';
      final doctorName = doctorUser?['full_name']?.toString().toLowerCase() ?? '';
      final specialty = doctor?['specialty']?.toString().toLowerCase() ?? '';
      final status = a['status']?.toString().toLowerCase() ?? '';
      final type = a['consultation_type']?.toString().toLowerCase() ?? '';
      final q = query.toLowerCase();

      return patientName.contains(q) ||
          patientEmail.contains(q) ||
          doctorName.contains(q) ||
          specialty.contains(q) ||
          status.contains(q) ||
          type.contains(q);
    }).toList();

    setState(() => filteredAppointments = results);
  }

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return const Color(0xFF38A169);
      case 'pending':
        return const Color(0xFFD69E2E);
      case 'cancelled':
        return const Color(0xFFE53E3E);
      default:
        return const Color(0xFF3182CE);
    }
  }

  IconData getConsultationIcon(String? type) {
    final t = type?.toLowerCase() ?? '';
    if (t.contains('video')) return Icons.video_call_rounded;
    if (t.contains('phone')) return Icons.phone_rounded;
    return Icons.person_rounded;
  }

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw).toLocal();
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      final hour = dt.hour > 12 ? dt.hour - 12 : dt.hour == 0 ? 12 : dt.hour;
      final min = dt.minute.toString().padLeft(2, '0');
      final ampm = dt.hour >= 12 ? 'PM' : 'AM';
      return '${months[dt.month - 1]} ${dt.day}, ${dt.year}  •  $hour:$min $ampm';
    } catch (_) {
      return raw;
    }
  }

  String _initials(String? name) {
    if (name == null || name.trim().isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return parts[0][0].toUpperCase();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FC),

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF4F46E5),
        ),
      )
          : CustomScrollView(
        slivers: [

          /// APP BAR
          SliverAppBar(
            expandedHeight: 190,
            pinned: true,
            backgroundColor: const Color(0xFF4F46E5),
            elevation: 0,

            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF3730A3),
                      Color(0xFF6366F1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),

                child: Stack(
                  children: [
                    // Decorative circles (matches other pages)
                    Positioned(
                      right: -30,
                      top: -20,
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.06),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 50,
                      bottom: -40,
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.06),
                        ),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.only(
                        left: 24,
                        top: 100,
                        right: 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            size: 40,
                            color: Colors.white,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            "${filteredAppointments.length} Appointments",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            "Search and manage appointments",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          /// SEARCH BAR
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: searchAppointments,
                  decoration: InputDecoration(
                    hintText: "Search appointments...",
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                      onPressed: () {
                        searchController.clear();
                        searchAppointments('');
                      },
                      icon: const Icon(Icons.clear),
                    )
                        : null,
                    border: InputBorder.none,
                    contentPadding:
                    const EdgeInsets.symmetric(vertical: 18),
                  ),
                ),
              ),
            ),
          ),

          /// EMPTY STATE
          if (filteredAppointments.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.search_off,
                        size: 70, color: Colors.grey[400]),
                    const SizedBox(height: 15),
                    Text(
                      "No appointments found",
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            )

          /// APPOINTMENT LIST
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final a = filteredAppointments[index];
                    final patient = a['patient'];
                    final doctor = a['doctors'];
                    final doctorUser = doctor?['user_profiles'];
                    final status = a['status']?.toString() ?? 'Unknown';
                    final statusColor = getStatusColor(status);
                    final consultationType =
                    a['consultation_type']?.toString();

                    return TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: Duration(
                          milliseconds:
                          350 + (index * 70).clamp(0, 500)),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) => Opacity(
                        opacity: value,
                        child: Transform.translate(
                          offset: Offset(0, 18 * (1 - value)),
                          child: child,
                        ),
                      ),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 12,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              /// TOP ROW — Patient + Status chip
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 28,
                                    backgroundColor: const Color(
                                        0xFF4F46E5)
                                        .withOpacity(0.12),
                                    child: Text(
                                      _initials(
                                          patient?['full_name']),
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF4F46E5),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          patient?['full_name'] ?? 'N/A',
                                          style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1A202C),
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          patient?['email'] ?? 'N/A',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey[600],
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Status chip
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: statusColor.withOpacity(0.12),
                                      borderRadius:
                                      BorderRadius.circular(20),
                                      border: Border.all(
                                        color:
                                        statusColor.withOpacity(0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      status[0].toUpperCase() +
                                          status.substring(1),
                                      style: TextStyle(
                                        color: statusColor,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 18),
                              Divider(color: Colors.grey.shade200),
                              const SizedBox(height: 14),

                              /// DOCTOR ROW
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor:
                                    Colors.grey.shade100,
                                    child: Icon(
                                      Icons.person_outline_rounded,
                                      size: 18,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Dr. ${doctorUser?['full_name'] ?? 'N/A'}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                            color: Color(0xFF2D3748),
                                          ),
                                        ),
                                        Text(
                                          doctor?['specialty'] ?? 'N/A',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[500],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12),

                              /// BOTTOM INFO ROW — Consultation type + DateTime
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius:
                                  BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    // Consultation type
                                    Icon(
                                      getConsultationIcon(
                                          consultationType),
                                      size: 16,
                                      color: const Color(0xFF4F46E5),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      consultationType ?? 'N/A',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: Color(0xFF4F46E5),
                                      ),
                                    ),
                                    const Spacer(),
                                    // Date/time
                                    Icon(
                                      Icons.access_time_rounded,
                                      size: 14,
                                      color: Colors.grey[500],
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      _formatDate(
                                          a['scheduled_at'].toString()),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: filteredAppointments.length,
                ),
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }
}