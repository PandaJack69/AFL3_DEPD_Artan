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
              // Header like HomePage
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                child: const Text(
                  "Form Pengiriman Internasional",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              
              // Main Form Card (like HomePage)
              Card(
                color: Colors.white,
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Kurir dan Berat section (similar to HomePage layout)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Form Pengiriman Internasional",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              // Dropdown kurir
                              Expanded(
                                child: DropdownButton<String>(
                                  isExpanded: true,
                                  value: selectedCourier,
                                  items: courierOptions
                                      .map(
                                        (c) => DropdownMenuItem(
                                          value: c,
                                          child: Text(c.toUpperCase()),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (v) => setState(() => selectedCourier = v ?? "pos"),
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Input berat
                              Expanded(
                                child: TextField(
                                  controller: weightController,
                                  keyboardType: TextInputType.number,
                                  decoration: const InputDecoration(
                                    labelText: 'Berat (gr)',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Origin section (similar to HomePage)
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Origin (Indonesia)",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Row(
                        children: [
                          // Dropdown provinsi asal
                          Expanded(
                            child: Consumer<HomeViewModel>(
                              builder: (context, vm, _) {
                                if (vm.provinceList.status == Status.loading) {
                                  return const SizedBox(
                                    height: 40,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: Colors.black,
                                      ),
                                    ),
                                  );
                                }
                                if (vm.provinceList.status == Status.error) {
                                  return Text(
                                    vm.provinceList.message ?? 'Error',
                                    style: const TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                    ),
                                  );
                                }

                                final provinces = vm.provinceList.data ?? [];
                                if (provinces.isEmpty) {
                                  return const Text('Tidak ada provinsi');
                                }

                                return DropdownButton<int>(
                                  isExpanded: true,
                                  value: selectedProvinceOriginId,
                                  hint: const Text('Pilih provinsi'),
                                  items: provinces
                                      .map(
                                        (p) => DropdownMenuItem<int>(
                                          value: p.id,
                                          child: Text(p.name ?? ''),
                                        ),
                                      )
                                      .toList(),
                                  onChanged: (newId) {
                                    setState(() {
                                      selectedProvinceOriginId = newId;
                                      selectedCityOriginId = null;
                                    });
                                    if (newId != null) {
                                      vm.getCityOriginList(newId);
                                    }
                                  },
                                );
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Dropdown kota asal
                          Expanded(
                            child: Consumer<HomeViewModel>(
                              builder: (context, vm, _) {
                                if (vm.cityOriginList.status == Status.notStarted) {
                                  return const Text(
                                    'Pilih provinsi dulu',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  );
                                }

                                if (vm.cityOriginList.status == Status.loading) {
                                  return const SizedBox(
                                    height: 40,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: Colors.black,
                                      ),
                                    ),
                                  );
                                }

                                if (vm.cityOriginList.status == Status.error) {
                                  return Text(
                                    vm.cityOriginList.message ?? 'Error',
                                    style: const TextStyle(color: Colors.red),
                                  );
                                }

                                if (vm.cityOriginList.status == Status.completed) {
                                  final cities = vm.cityOriginList.data ?? [];

                                  if (cities.isEmpty) {
                                    return const Text(
                                      'Tidak ada kota',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    );
                                  }

                                  final validIds = cities.map((c) => c.id).toSet();
                                  final validValue = validIds.contains(selectedCityOriginId)
                                      ? selectedCityOriginId
                                      : null;

                                  return DropdownButton<int>(
                                    isExpanded: true,
                                    value: validValue,
                                    hint: const Text('Pilih kota'),
                                    items: cities
                                        .map(
                                          (c) => DropdownMenuItem<int>(
                                            value: c.id,
                                            child: Text(c.name ?? ''),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (newId) {
                                      setState(() {
                                        selectedCityOriginId = newId;
                                      });
                                    },
                                  );
                                }

                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                        ],
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Destination section (similar to HomePage but for country)
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Destination (Luar Negeri)",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 8),
                      
                      // Country selection (modified to match HomePage style)
                      InkWell(
                        onTap: _openCountrySearch,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[400]!),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  selectedCountryName ?? "Pilih Negara Tujuan",
                                  style: TextStyle(
                                    color: selectedCountryName != null 
                                        ? Colors.black 
                                        : Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              Icon(
                                Icons.arrow_drop_down,
                                color: Colors.grey[600],
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Tombol Hitung (same style as HomePage)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            // Validasi semua field sudah terisi
                            if (selectedCityOriginId != null &&
                                selectedCountryId != null &&
                                weightController.text.isNotEmpty &&
                                selectedCourier.isNotEmpty) {
                              final weight =
                                  int.tryParse(weightController.text) ?? 0;
                              // Validasi berat harus lebih dari 0
                              if (weight <= 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Berat harus lebih dari 0'),
                                    backgroundColor: Colors.redAccent,
                                  ),
                                );
                                return;
                              }
                              // Panggil API untuk cek ongkir internasional
                              homeViewModel.checkInternationalShipmentCost(
                                selectedCityOriginId.toString(),
                                selectedCountryId!,
                                weight,
                                selectedCourier,
                              );
                            } else {
                              // Tampilkan pesan error jika ada field yang kosong
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Lengkapi semua field!'),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,
                            padding: const EdgeInsets.all(16),
                          ),
                          child: const Text(
                            "Hitung Ongkir Internasional",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Results Card (same style as HomePage)
              Card(
                color: Colors.blue[50],
                elevation: 2,
                child: Consumer<HomeViewModel>(
                  builder: (context, vm, _) {
                    // Tampilkan hasil sesuai status dari API
                    switch (vm.internationalCostList.status) {
                      case Status.loading:
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: Colors.black,
                            ),
                          ),
                        );
                      case Status.error:
                        return Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Center(
                            child: Text(
                              vm.internationalCostList.message ?? 'Error',
                              style: const TextStyle(color: Colors.red),
                            ),
                          ),
                        );
                      case Status.completed:
                        if (vm.internationalCostList.data == null ||
                            vm.internationalCostList.data!.isEmpty) {
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(
                              child: Text("Tidak ada data ongkir."),
                            ),
                          );
                        }
                        // Tampilkan list ongkir dalam bentuk card
                        return ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: vm.internationalCostList.data?.length ?? 0,
                          itemBuilder: (context, index) {
                            final costData = vm.internationalCostList.data!.elementAt(index);
                            return InkWell(
                              onTap: () => _showDetailBottomSheet(context, costData),
                              child: CardCostI(costData),
                            );
                          },
                        );
                      default:
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(
                            child: Text(
                              "Pilih kota, negara, dan klik Hitung Ongkir terlebih dulu.",
                              style: TextStyle(color: Colors.black),
                            ),
                          ),
                        );
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        
        // Overlay loading untuk proses background (same as HomePage)
        Consumer<HomeViewModel>(
          builder: (context, vm, _) {
            if (vm.isLoading) {
              return Container(
                color: Colors.black,
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }
}