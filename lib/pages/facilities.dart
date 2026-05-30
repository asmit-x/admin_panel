import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Facilities extends StatefulWidget {
  const Facilities({super.key});

  @override
  State<Facilities> createState() => _FacilitiesState();
}

class _FacilitiesState extends State<Facilities> {
  final supabase = Supabase.instance.client;

  List facilities = [];
  List filteredFacilities = [];

  bool isLoading = true;

  final TextEditingController searchController =
  TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchFacilities();
  }

  Future<void> fetchFacilities() async {
    try {
      final data = await supabase
          .from('facilities')
          .select('name, type, province, district');

      setState(() {
        facilities = data;
        filteredFacilities = data;
        isLoading = false;
      });
    } catch (e) {
      print("Error: $e");

      setState(() {
        isLoading = false;
      });
    }
  }

  void searchFacilities(String query) {
    final results = facilities.where((facility) {
      final name =
          facility['name']?.toString().toLowerCase() ?? '';

      final type =
          facility['type']?.toString().toLowerCase() ?? '';

      final province =
          facility['province']?.toString().toLowerCase() ?? '';

      final district =
          facility['district']?.toString().toLowerCase() ?? '';

      final searchText = query.toLowerCase();

      return name.contains(searchText) ||
          type.contains(searchText) ||
          province.contains(searchText) ||
          district.contains(searchText);
    }).toList();

    setState(() {
      filteredFacilities = results;
    });
  }

  Color getTypeColor(String type) {
    type = type.toLowerCase();

    if (type.contains("hospital")) {
      return Colors.red;
    } else if (type.contains("clinic")) {
      return Colors.green;
    } else if (type.contains("health")) {
      return Colors.blue;
    } else {
      return Colors.orange;
    }
  }

  IconData getFacilityIcon(String type) {
    type = type.toLowerCase();

    if (type.contains("hospital")) {
      return Icons.local_hospital;
    } else if (type.contains("clinic")) {
      return Icons.medical_services;
    } else {
      return Icons.health_and_safety;
    }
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

          : CustomScrollView(
        slivers: [

          /// APP BAR
          SliverAppBar(
            expandedHeight: 190,
            pinned: true,
            backgroundColor: Colors.teal,

            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xff00897b),
                      Color(0xff26a69a),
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
                        Icons.apartment,
                        size: 45,
                        color: Colors.white,
                      ),

                      const SizedBox(height: 14),

                      Text(
                        "${filteredFacilities.length} Healthcare Facilities",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        "Search and manage facilities",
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

          /// SEARCH BAR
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
                      color:
                      Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),

                child: TextField(
                  controller: searchController,
                  onChanged: searchFacilities,

                  decoration: InputDecoration(
                    hintText:
                    "Search facilities...",

                    prefixIcon: const Icon(
                      Icons.search,
                    ),

                    suffixIcon:
                    searchController.text.isNotEmpty
                        ? IconButton(
                      onPressed: () {
                        searchController
                            .clear();

                        searchFacilities('');
                      },

                      icon: const Icon(
                        Icons.clear,
                      ),
                    )
                        : null,

                    border: InputBorder.none,

                    contentPadding:
                    const EdgeInsets.symmetric(
                      vertical: 18,
                    ),
                  ),
                ),
              ),
            ),
          ),

          /// EMPTY STATE
          filteredFacilities.isEmpty
              ? SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: const [

                  Icon(
                    Icons.search_off,
                    size: 70,
                    color: Colors.grey,
                  ),

                  SizedBox(height: 15),

                  Text(
                    "No facilities found",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          )

          /// GRID
              : SliverPadding(
            padding:
            const EdgeInsets.symmetric(
              horizontal: 20,
            ),

            sliver: SliverGrid(
              delegate:
              SliverChildBuilderDelegate(
                    (context, index) {
                  final facility =
                  filteredFacilities[index];

                  final type =
                      facility['type'] ??
                          'Unknown';

                  final typeColor =
                  getTypeColor(type);

                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                      BorderRadius.circular(
                          24),

                      boxShadow: [

                        BoxShadow(
                          color: Colors.black
                              .withOpacity(
                              0.05),

                          blurRadius: 12,
                          offset:
                          const Offset(
                              0, 5),
                        ),
                      ],
                    ),

                    child: Padding(
                      padding:
                      const EdgeInsets.all(
                          18),

                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                        children: [

                          /// TOP ROW
                          Row(
                            mainAxisAlignment:
                            MainAxisAlignment
                                .spaceBetween,

                            children: [

                              CircleAvatar(
                                radius: 28,
                                backgroundColor:
                                typeColor
                                    .withOpacity(
                                    0.15),

                                child: Icon(
                                  getFacilityIcon(
                                      type),

                                  color:
                                  typeColor,
                                  size: 28,
                                ),
                              ),

                              Container(
                                padding:
                                const EdgeInsets
                                    .symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),

                                decoration:
                                BoxDecoration(
                                  color: typeColor
                                      .withOpacity(
                                      0.12),

                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                      20),
                                ),

                                child: Text(
                                  type,

                                  style:
                                  TextStyle(
                                    color:
                                    typeColor,
                                    fontWeight:
                                    FontWeight
                                        .bold,
                                    fontSize:
                                    12,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                              height: 20),

                          /// NAME
                          Text(
                            facility['name'] ??
                                '',

                            maxLines: 2,
                            overflow:
                            TextOverflow
                                .ellipsis,

                            style:
                            const TextStyle(
                              fontSize: 19,
                              fontWeight:
                              FontWeight
                                  .bold,
                            ),
                          ),

                          const Spacer(),

                          /// LOCATION CARD
                          Container(
                            width:
                            double.infinity,

                            padding:
                            const EdgeInsets
                                .all(14),

                            decoration:
                            BoxDecoration(
                              color: Colors
                                  .grey.shade100,

                              borderRadius:
                              BorderRadius
                                  .circular(
                                  16),
                            ),

                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                              children: [

                                Row(
                                  children: [

                                    Icon(
                                      Icons
                                          .location_on_outlined,
                                      size:
                                      18,
                                      color: Colors
                                          .grey[
                                      700],
                                    ),

                                    const SizedBox(
                                        width:
                                        6),

                                    Expanded(
                                      child:
                                      Text(
                                        facility['district'] ??
                                            'N/A',

                                        overflow:
                                        TextOverflow.ellipsis,

                                        style:
                                        const TextStyle(
                                          fontWeight:
                                          FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(
                                    height:
                                    8),

                                Text(
                                  facility['province'] ??
                                      'N/A',

                                  style:
                                  TextStyle(
                                    color: Colors
                                        .grey[
                                    700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount:
                filteredFacilities.length,
              ),

              gridDelegate:
              SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount:
                MediaQuery.of(context)
                    .size
                    .width <
                    700
                    ? 1
                    : 2,

                crossAxisSpacing: 18,
                mainAxisSpacing: 18,

                childAspectRatio:
                MediaQuery.of(context)
                    .size
                    .width <
                    700
                    ? 1.5
                    : 1.0,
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