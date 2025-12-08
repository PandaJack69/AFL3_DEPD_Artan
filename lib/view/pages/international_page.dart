part of 'pages.dart';

class InternationalPage extends StatefulWidget {
  const InternationalPage({super.key});

  @override
  State<InternationalPage> createState() => _InternationalPageState();
}

class _InternationalPageState extends State<InternationalPage> {
  late HomeViewModel homeViewModel;

  // Controller input
  final weightController = TextEditingController();
  
  // -- UPDATE: Tambahkan variabel untuk menyimpan Nama Negara agar bisa ditampilkan
  String? selectedCountryId; 
  String? selectedCountryName; 

  final List<String> courierOptions = ["pos", "tiki", "jne", "expedito"];
  String selectedCourier = "pos";

  int? selectedProvinceOriginId;
  int? selectedCityOriginId;

  @override
  void initState() {
    super.initState();
    homeViewModel = Provider.of<HomeViewModel>(context, listen: false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (homeViewModel.provinceList.status == Status.notStarted) {
        homeViewModel.getProvinceList();
      }
    });
  }

  @override
  void dispose() {
    weightController.dispose();
    super.dispose();
  }

  void _showDetailBottomSheet(BuildContext context, var costData) {
   
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return BottomSheetsCostI(
          cost: costData,
          onSelect: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text("Layanan dipilih: ${costData.service}"),
                backgroundColor: Colors.green,
              ),
            );
          },
        );
      },
    );
  }

  // -- FUNGSI BARU: Membuka Halaman Pencarian
  void _openCountrySearch() async {
    final result = await showSearch(
      context: context,
      delegate: CountrySearchDelegate(homeViewModel),
    );

    // Jika user memilih negara (result tidak null)
    if (result != null) {
      setState(() {
        selectedCountryId = result.id; // Simpan ID untuk API
        selectedCountryName = result.name; // Simpan Nama untuk Tampilan
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 8, top: 8),
                child: const Text(
                  "Cek Ongkir Luar Negeri",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),

              Card(
                color: Colors.white,
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // 1. Kurir & Berat (Tetap)
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Kurir", style: TextStyle(fontSize: 12, color: Colors.grey)),
                                DropdownButton<String>(
                                  isExpanded: true,
                                  value: selectedCourier,
                                  items: courierOptions.map((c) => DropdownMenuItem(value: c, child: Text(c.toUpperCase()))).toList(),
                                  onChanged: (v) => setState(() => selectedCourier = v ?? "pos"),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextField(
                              controller: weightController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(labelText: 'Berat (gr)'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 2. ORIGIN (Tetap)
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text("Asal (Indonesia)", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: Consumer<HomeViewModel>(
                              builder: (context, vm, _) {
                                final provinces = vm.provinceList.data ?? [];
                                return DropdownButton<int>(
                                  isExpanded: true,
                                  value: selectedProvinceOriginId,
                                  hint: const Text('Provinsi'),
                                  items: provinces.map((p) => DropdownMenuItem(value: p.id, child: Text(p.name ?? ''))).toList(),
                                  onChanged: (newId) {
                                    setState(() {
                                      selectedProvinceOriginId = newId;
                                      selectedCityOriginId = null;
                                    });
                                    if (newId != null) vm.getCityOriginList(newId);
                                  },
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Consumer<HomeViewModel>(
                              builder: (context, vm, _) {
                                final cities = vm.cityOriginList.data ?? [];
                                final validValue = cities.any((c) => c.id == selectedCityOriginId) ? selectedCityOriginId : null;
                                return DropdownButton<int>(
                                  isExpanded: true,
                                  value: validValue,
                                  hint: const Text('Kota'),
                                  items: cities.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name ?? ''))).toList(),
                                  onChanged: (newId) => setState(() => selectedCityOriginId = newId),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 3. DESTINATION (MODIFIKASI UTAMA DISINI)
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text("Tujuan (Luar Negeri)", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      const SizedBox(height: 8),
                      
                      // Widget Tampilan Input Search
                      InkWell(
                        onTap: _openCountrySearch, // Buka Search Delegate
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                // Tampilkan nama negara jika sudah dipilih, jika belum tampilkan hint
                                selectedCountryName ?? "Pilih Negara Tujuan", 
                                style: TextStyle(
                                  color: selectedCountryName != null ? Colors.black : Colors.grey[600],
                                  fontSize: 16,
                                ),
                              ),
                              const Icon(Icons.search, color: Colors.grey),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // 4. TOMBOL HITUNG
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            // Validasi Input
                            if (selectedCityOriginId != null &&
                                selectedCountryId != null && 
                                weightController.text.isNotEmpty) {
                              
                              final weight = int.tryParse(weightController.text) ?? 0;

                              homeViewModel.checkInternationalShipmentCost(
                                selectedCityOriginId.toString(),
                                selectedCountryId!, 
                                weight,
                                selectedCourier,
                              );
                              
                              // Tutup keyboard
                              FocusScope.of(context).unfocus();
                              
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text("Mohon lengkapi semua data!")),
                              );
                            }
                          },
                          child: const Text("Cek Ongkir Internasional", style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // --- HASIL ONGKIR (Tetap) ---
              Card(
                color: Colors.blue[50],
                elevation: 2,
                child: Consumer<HomeViewModel>(
                  builder: (context, vm, _) {
                    switch (vm.internationalCostList.status) {
                      case Status.loading:
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      case Status.error:
                        return Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Center(
                            child: Text(
                              vm.internationalCostList.message ?? 'Terjadi Kesalahan',
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        );
                      case Status.completed:
                        final costs = vm.internationalCostList.data ?? [];
                        if (costs.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(child: Text("Tidak ada data ongkir tersedia.")),
                          );
                        }
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: costs.length,
                          itemBuilder: (context, index) {
                            final costData = costs[index];
                            return InkWell(
                              onTap: () => _showDetailBottomSheet(context, costData),
                              child: CardCostI(costData),
                            );
                          },
                        );
                      default:
                        return const SizedBox.shrink();
                    }
                  },
                ),
              ),
            ],
          ),
        ),

        // --- LOADING OVERLAY (Tetap) ---
        Consumer<HomeViewModel>(
          builder: (context, vm, _) {
            if (vm.isLoading) {
              return Container(
                color: Colors.black54,
                child: const Center(child: CircularProgressIndicator(color: Colors.white)),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }
}