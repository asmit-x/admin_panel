import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Referrals extends StatefulWidget {
  const Referrals({super.key});

  @override
  State<Referrals> createState() => _ReferralsState();
}

class _ReferralsState extends State<Referrals> {
  final supabase = Supabase.instance.client;

  List referrals = [];
  List filteredReferrals = [];

  bool isLoading = true;
  String? errorMessage;

  final TextEditingController searchController =
  TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchReferrals();
  }

  Future<void> fetchReferrals() async {
    try {
      final data = await supabase.from('referrals').select(
          'ref_no, created_at, doctor_id, from_facility_id, to_facility_id, '
              'patient_name, patient_age, patient_sex, patient_contact, diagnosis, '
              'reason_for_referral, urgency, investigations_done, treatment_given, '
              'status, pdf_path, patient_id');

      setState(() {
        referrals = data;
        filteredReferrals = data;
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  void searchReferrals(String query) {
    final results = referrals.where((referral) {
      final searchText = query.toLowerCase();

      final fields = [
        'ref_no',
        'patient_name',
        'diagnosis',
        'status',
        'urgency',
        'reason_for_referral',
      ];

      return fields.any(
            (field) => (referral[field]
            ?.toString()
            .toLowerCase() ??
            '')
            .contains(searchText),
      );
    }).toList();

    setState(() {
      filteredReferrals = results;
    });
  }

  Color urgencyColor(String? urgency) {
    switch (urgency?.toLowerCase()) {
      case 'emergency':
        return Colors.red;
      case 'urgent':
        return Colors.orange;
      case 'routine':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  Color statusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'completed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
  }

  Widget infoTile(
      IconData icon,
      String title,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Icon(
            icon,
            size: 18,
            color: Colors.grey.shade700,
          ),

          const SizedBox(width: 10),

          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                ),

                children: [

                  TextSpan(
                    text: "$title: ",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  TextSpan(
                    text: value,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff4f7fc),

      body: isLoading

          ? const Center(
        child: CircularProgressIndicator(),
      )

          : errorMessage != null

          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),

          child: Column(
            mainAxisAlignment:
            MainAxisAlignment.center,

            children: [

              const Icon(
                Icons.error_outline,
                size: 70,
                color: Colors.red,
              ),

              const SizedBox(height: 16),

              Text(
                errorMessage!,
                textAlign: TextAlign.center,

                style: const TextStyle(
                  color: Colors.red,
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    isLoading = true;
                    errorMessage = null;
                  });

                  fetchReferrals();
                },

                icon: const Icon(Icons.refresh),

                label: const Text("Retry"),
              ),
            ],
          ),
        ),
      )

          : CustomScrollView(
        slivers: [

          /// APP BAR
          SliverAppBar(
            expandedHeight: 190,
            pinned: true,
            backgroundColor: Colors.deepPurple,

            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xff5e35b1),
                      Color(0xff7e57c2),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),

                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 24,
                    top: 100,
                    right: 24,
                  ),

                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [

                      const Icon(
                        Icons.send_to_mobile,
                        color: Colors.white,
                        size: 46,
                      ),

                      const SizedBox(height: 14),

                      Text(
                        "${filteredReferrals.length} Referrals",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        "Track and manage patient referrals",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          /// SEARCH
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),

              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                  BorderRadius.circular(18),

                  boxShadow: [

                    BoxShadow(
                      color: Colors.black
                          .withOpacity(0.05),

                      blurRadius: 10,
                      offset:
                      const Offset(0, 4),
                    ),
                  ],
                ),

                child: TextField(
                  controller: searchController,
                  onChanged:
                  searchReferrals,

                  decoration: InputDecoration(
                    hintText:
                    "Search referrals...",

                    prefixIcon:
                    const Icon(Icons.search),

                    border:
                    InputBorder.none,

                    contentPadding:
                    const EdgeInsets
                        .symmetric(
                      vertical: 18,
                    ),
                  ),
                ),
              ),
            ),
          ),

          /// EMPTY
          filteredReferrals.isEmpty
              ? SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment
                    .center,

                children: const [

                  Icon(
                    Icons.folder_off,
                    size: 70,
                    color: Colors.grey,
                  ),

                  SizedBox(height: 14),

                  Text(
                    "No referrals found",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          )

          /// LIST
              : SliverPadding(
            padding:
            const EdgeInsets.symmetric(
              horizontal: 20,
            ),

            sliver: SliverList(
              delegate:
              SliverChildBuilderDelegate(
                    (context, index) {
                  final referral =
                  filteredReferrals[
                  index];

                  final urgency =
                  referral['urgency']
                      ?.toString();

                  final status =
                  referral['status']
                      ?.toString();

                  return Container(
                    margin:
                    const EdgeInsets
                        .only(
                      bottom: 20,
                    ),

                    decoration:
                    BoxDecoration(
                      color: Colors.white,

                      borderRadius:
                      BorderRadius
                          .circular(
                          24),

                      boxShadow: [

                        BoxShadow(
                          color: Colors
                              .black
                              .withOpacity(
                              0.05),

                          blurRadius:
                          12,
                          offset:
                          const Offset(
                              0, 5),
                        ),
                      ],
                    ),

                    child: Padding(
                      padding:
                      const EdgeInsets
                          .all(22),

                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                        children: [

                          /// TOP
                          Row(
                            children: [

                              CircleAvatar(
                                radius:
                                30,

                                backgroundColor:
                                Colors.deepPurple.shade100,

                                child:
                                Icon(
                                  Icons
                                      .description,

                                  color: Colors
                                      .deepPurple
                                      .shade700,

                                  size:
                                  30,
                                ),
                              ),

                              const SizedBox(
                                  width:
                                  16),

                              Expanded(
                                child:
                                Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,

                                  children: [

                                    Text(
                                      referral['patient_name'] ??
                                          'N/A',

                                      style:
                                      const TextStyle(
                                        fontSize:
                                        20,
                                        fontWeight:
                                        FontWeight.bold,
                                      ),
                                    ),

                                    const SizedBox(
                                        height:
                                        6),

                                    Text(
                                      "Ref No: ${referral['ref_no'] ?? 'N/A'}",

                                      style:
                                      TextStyle(
                                        color:
                                        Colors.grey.shade700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                              height:
                              20),

                          /// STATUS + URGENCY
                          Wrap(
                            spacing:
                            10,
                            runSpacing:
                            10,

                            children: [

                              if (status !=
                                  null)
                                Container(
                                  padding:
                                  const EdgeInsets.symmetric(
                                    horizontal:
                                    14,
                                    vertical:
                                    8,
                                  ),

                                  decoration:
                                  BoxDecoration(
                                    color: statusColor(status).withOpacity(
                                        0.12),

                                    borderRadius:
                                    BorderRadius.circular(
                                        20),
                                  ),

                                  child:
                                  Text(
                                    status.toUpperCase(),

                                    style:
                                    TextStyle(
                                      color:
                                      statusColor(status),

                                      fontWeight:
                                      FontWeight.bold,
                                    ),
                                  ),
                                ),

                              if (urgency !=
                                  null)
                                Container(
                                  padding:
                                  const EdgeInsets.symmetric(
                                    horizontal:
                                    14,
                                    vertical:
                                    8,
                                  ),

                                  decoration:
                                  BoxDecoration(
                                    color: urgencyColor(urgency).withOpacity(
                                        0.12),

                                    borderRadius:
                                    BorderRadius.circular(
                                        20),
                                  ),

                                  child:
                                  Text(
                                    urgency.toUpperCase(),

                                    style:
                                    TextStyle(
                                      color:
                                      urgencyColor(urgency),

                                      fontWeight:
                                      FontWeight.bold,
                                    ),
                                  ),
                                ),
                            ],
                          ),

                          const SizedBox(
                              height:
                              24),

                          Divider(
                            color: Colors
                                .grey
                                .shade300,
                          ),

                          const SizedBox(
                              height:
                              18),

                          /// DETAILS
                          infoTile(
                            Icons.person,
                            "Patient",
                            referral['patient_name'] ??
                                'N/A',
                          ),

                          infoTile(
                            Icons.cake,
                            "Age",
                            referral['patient_age']
                                ?.toString() ??
                                'N/A',
                          ),

                          infoTile(
                            Icons.wc,
                            "Sex",
                            referral['patient_sex'] ??
                                'N/A',
                          ),

                          infoTile(
                            Icons.phone,
                            "Contact",
                            referral['patient_contact']
                                ?.toString() ??
                                'N/A',
                          ),

                          infoTile(
                            Icons.medical_information,
                            "Diagnosis",
                            referral['diagnosis'] ??
                                'N/A',
                          ),

                          infoTile(
                            Icons.note_alt,
                            "Reason",
                            referral['reason_for_referral'] ??
                                'N/A',
                          ),

                          infoTile(
                            Icons.science,
                            "Investigations",
                            referral['investigations_done'] ??
                                'N/A',
                          ),

                          infoTile(
                            Icons.medication,
                            "Treatment",
                            referral['treatment_given'] ??
                                'N/A',
                          ),

                          infoTile(
                            Icons.calendar_today,
                            "Created At",
                            referral['created_at']
                                ?.toString() ??
                                'N/A',
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount:
                filteredReferrals
                    .length,
              ),
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 20),
          ),
        ],
      ),
    );
  }
}