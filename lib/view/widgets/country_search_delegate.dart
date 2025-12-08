import 'package:depd_mvvm_2025/viewmodel/home_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:depd_mvvm_2025/data/response/status.dart';
import 'package:depd_mvvm_2025/model/model.dart'; // Pastikan import model Country

class CountrySearchDelegate extends SearchDelegate<Country?> {
  final HomeViewModel homeViewModel;

  CountrySearchDelegate(this.homeViewModel);

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    // Trigger pencarian saat user menekan enter/search
    if (query.length >= 3) {
      Future.microtask(() {
        homeViewModel.getCountryList(query: query);
      });
    }

    return Consumer<HomeViewModel>(
      builder: (context, vm, _) {
        if (vm.countryList.status == Status.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (vm.countryList.status == Status.error) {
          return Center(child: Text(vm.countryList.message.toString()));
        }

        final countries = vm.countryList.data ?? [];
        if (countries.isEmpty) {
          return const Center(child: Text("Negara tidak ditemukan"));
        }

        return ListView.builder(
          itemCount: countries.length,
          itemBuilder: (context, index) {
            final country = countries[index];
            return ListTile(
              title: Text(country.name ?? '-'),
              subtitle: Text("Code: ${country.id}"), // Sesuaikan field model
              onTap: () {
                // Kembalikan object country yang dipilih ke halaman sebelumnya
                close(context, country);
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: const Text("Ketik minimal 3 huruf untuk mencari negara..."),
    );
  }
}