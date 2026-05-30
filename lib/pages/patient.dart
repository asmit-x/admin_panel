import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Patient extends StatefulWidget {
  const Patient({super.key});

  @override
  State<Patient> createState() => _PatientState();
}

class _PatientState extends State<Patient> {
  final supabase = Supabase.instance.client;

  List patients = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchPatients();
  }

  Future<void> fetchPatients() async {
    try {
      final data = await supabase.from('patients').select('''
            id,
            gender,
            blood_group,
            address,
            user_profiles!patients_user_id_fkey(
              full_name,
              email,
              role
            )
          ''').eq('user_profiles.role', 'patient');

      setState(() {
        patients = data;
        isLoading = false;
      });
    } catch (e) {
      print("Fetch error: $e");

      setState(() {
        isLoading = false;
      });
    }
  }

  Widget buildInfoChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text(
          "Patients",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )

          : patients.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(
              Icons.people_outline,
              size: 70,
              color: Colors.grey,
            ),
            SizedBox(height: 15),
            Text(
              "No patients found",
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      )

          : Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// HEADER CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.blue.shade600,
                    Colors.blue.shade400,
                  ],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [

                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.people,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),

                  const SizedBox(width: 16),

                  Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [

                      const Text(
                        "Total Patients",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 15,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        "${patients.length}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              "Patient Records",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            /// TABLE CARD
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                  BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color:
                      Colors.black.withOpacity(0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),

                child: ClipRRect(
                  borderRadius:
                  BorderRadius.circular(20),

                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,

                    child: DataTable(
                      headingRowColor:
                      MaterialStateProperty.all(
                        Colors.blue.shade50,
                      ),

                      dataRowMinHeight: 70,
                      dataRowMaxHeight: 80,

                      columns: const [

                        DataColumn(
                          label: Text(
                            "Patient",
                            style: TextStyle(
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ),

                        DataColumn(
                          label: Text(
                            "Gender",
                            style: TextStyle(
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ),

                        DataColumn(
                          label: Text(
                            "Blood Group",
                            style: TextStyle(
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ),

                        DataColumn(
                          label: Text(
                            "Address",
                            style: TextStyle(
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ),
                      ],

                      rows: patients
                          .map<DataRow>((pat) {
                        final user =
                        pat['user_profiles'];

                        return DataRow(
                          cells: [

                            /// PATIENT INFO
                            DataCell(
                              Row(
                                children: [

                                  CircleAvatar(
                                    backgroundColor:
                                    Colors.blue
                                        .shade100,
                                    child: Text(
                                      (user?[
                                      'full_name']
                                          ??
                                          'N')
                                          .toString()
                                          .substring(
                                          0, 1)
                                          .toUpperCase(),
                                      style:
                                      TextStyle(
                                        color: Colors
                                            .blue
                                            .shade700,
                                        fontWeight:
                                        FontWeight
                                            .bold,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(
                                      width: 12),

                                  Column(
                                    mainAxisAlignment:
                                    MainAxisAlignment
                                        .center,
                                    crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,
                                    children: [

                                      Text(
                                        user?['full_name'] ??
                                            'N/A',
                                        style:
                                        const TextStyle(
                                          fontWeight:
                                          FontWeight
                                              .bold,
                                        ),
                                      ),

                                      const SizedBox(
                                          height: 4),

                                      Text(
                                        user?['email'] ??
                                            'N/A',
                                        style:
                                        TextStyle(
                                          color: Colors
                                              .grey[
                                          700],
                                          fontSize:
                                          13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            /// GENDER
                            DataCell(
                              buildInfoChip(
                                pat['gender']
                                    ?.toString() ??
                                    'N/A',
                                Colors.purple,
                              ),
                            ),

                            /// BLOOD GROUP
                            DataCell(
                              buildInfoChip(
                                pat['blood_group']
                                    ?.toString() ??
                                    'N/A',
                                Colors.red,
                              ),
                            ),

                            /// ADDRESS
                            DataCell(
                              SizedBox(
                                width: 220,
                                child: Text(
                                  pat['address']
                                      ?.toString() ??
                                      'N/A',
                                  overflow:
                                  TextOverflow
                                      .ellipsis,
                                ),
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}