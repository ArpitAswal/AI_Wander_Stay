import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_dimens.dart';
import '../../../../core/extensions/app_strings.dart';
import '../cubit/home_cubit.dart';

/// A search bar widget that lets users search Booking.com stays by city or destination.
class CitySearchBar extends StatefulWidget {
  const CitySearchBar({super.key});

  @override
  State<CitySearchBar> createState() => _CitySearchBarState();
}

class _CitySearchBarState extends State<CitySearchBar> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    // Ensuring disposable resources are closed per agents.md rules
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: context.strings.enterCityCode,
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppDimens.paddingSmall + 4.0), // ~12.0
              ),
            ),
            textInputAction: TextInputAction.search,
            onSubmitted: (val) => context.read<HomeCubit>().searchHotelsRequested(val),
          ),
        ),
        const SizedBox(width: AppDimens.paddingSmall),
        ElevatedButton(
          onPressed: () => context.read<HomeCubit>().searchHotelsRequested(_controller.text),
          child: Text(context.strings.search),
        ),
      ],
    );
  }
}
