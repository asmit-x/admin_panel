import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Healthposts extends StatefulWidget {
  const Healthposts({super.key});

  @override
  State<Healthposts> createState() => _HealthpostsState();
}

class _HealthpostsState extends State<Healthposts> {
  final supabase = Supabase.instance.client;

  List healthposts = [];
  List filteredHealthposts = [];

  bool isLoading = true;

  final TextEditingController searchController =
  TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchHealthposts();
  }

  Future<void> fetchHealthposts() async {
    try {
      final data = await supabase
          .from('healthposts')
          .select(
          'name, province, district, municipality, ward');

      setState(() {
        healthposts = data;
        filteredHealthposts = data;
        isLoading = false;
      });
    } catch (e) {
      print("Error: $e");

      setState(() {
        isLoading = false;
      });
    }
  }

  void searchHealthposts(String query) {
    final results = healthposts.where((healthpost) {
      final name =
          healthpost['name']?.toString().toLowerCase() ?? '';

      final district =
          healthpost['district']
              ?.toString()
              .toLowerCase() ??
              '';

      final municipality =
          healthpost['municipality']
              ?.toString()
              .toLowerCase() ??
              '';

      final province =
          healthpost['province']
              ?.toString()
              .toLowerCase() ??
              '';

      final searchText = query.toLowerCase();

      return name.contains(searchText) ||
          district.contains(searchText) ||
          municipality.contains(searchText) ||
          province.contains(searchText);
    }).toList();

    setState(() {
      filteredHealthposts = results;
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  Widget buildLocationRow(
      IconData icon,
      String title,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),

      child: Row(
        children: [

          Icon(
            icon,
            size: 18,
            color: Colors.grey.shade700,
          ),

          const SizedBox(width: 10),

          Text(
            "$title: ",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          Expanded(
            child: Text(
              value,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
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
            expandedHeight: 180,
            pinned: true,
            backgroundColor: Colors.green,

            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xff2e7d32),
                      Color(0xff43a047),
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
                        Icons.local_hospital,
                        size: 35,
                        color: Colors.white,
                      ),

                      const SizedBox(height: 14),

                      Text(
                        "${filteredHealthposts.length} Healthposts",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 6),

                      const Text(
                        "Search and manage healthposts",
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
                  onChanged: searchHealthposts,

                  decoration: InputDecoration(
                    hintText:
                    "Search healthposts...",

                    prefixIcon:
                    const Icon(Icons.search),

                    suffixIcon:
                    searchController.text
                        .isNotEmpty
                        ? IconButton(
                      onPressed: () {
                        searchController
                            .clear();

                        searchHealthposts(
                            '');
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
          filteredHealthposts.isEmpty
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
                    "No healthposts found",
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          )

          /// HEALTHPOST LIST
              : SliverPadding(
            padding:
            const EdgeInsets.symmetric(
              horizontal: 20,
            ),

            sliver: SliverList(
              delegate:
              SliverChildBuilderDelegate(
                    (context, index) {
                  final healthpost =
                  filteredHealthposts[
                  index];

                  return Container(
                    margin:
                    const EdgeInsets.only(
                      bottom: 18,
                    ),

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
                          20),

                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment
                            .start,

                        children: [

                          /// TOP ROW
                          Row(
                            children: [

                              CircleAvatar(
                                radius: 30,
                                backgroundColor:
                                Colors.green
                                    .shade100,

                                child: Icon(
                                  Icons
                                      .health_and_safety,
                                  color: Colors
                                      .green
                                      .shade700,
                                  size: 30,
                                ),
                              ),

                              const SizedBox(
                                  width: 16),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment
                                      .start,

                                  children: [

                                    Text(
                                      healthpost[
                                      'name'] ??
                                          '',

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

                                    Container(
                                      padding:
                                      const EdgeInsets.symmetric(
                                        horizontal:
                                        12,
                                        vertical:
                                        6,
                                      ),

                                      decoration:
                                      BoxDecoration(
                                        color: Colors.green.withOpacity(
                                            0.12),

                                        borderRadius:
                                        BorderRadius.circular(
                                            20),
                                      ),

                                      child:
                                      Text(
                                        "Ward ${healthpost['ward'] ?? 'N/A'}",

                                        style:
                                        TextStyle(
                                          color:
                                          Colors.green.shade700,
                                          fontWeight:
                                          FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(
                              height: 22),

                          Divider(
                            color: Colors
                                .grey.shade300,
                          ),

                          const SizedBox(
                              height: 18),

                          /// LOCATION DETAILS
                          buildLocationRow(
                            Icons.map_outlined,
                            "Province",
                            healthpost[
                            'province'] ??
                                'N/A',
                          ),

                          buildLocationRow(
                            Icons.location_city,
                            "District",
                            healthpost[
                            'district'] ??
                                'N/A',
                          ),

                          buildLocationRow(
                            Icons.apartment,
                            "Municipality",
                            healthpost[
                            'municipality'] ??
                                'N/A',
                          ),
                        ],
                      ),
                    ),
                  );
                },
                childCount:
                filteredHealthposts.length,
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