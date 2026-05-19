import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../items/domain/entities/item_entity.dart';
import '../providers/claims_provider.dart';

class ClaimFormPage extends ConsumerStatefulWidget {
  const ClaimFormPage({super.key, required this.item});

  final ItemEntity item;

  @override
  ConsumerState<ClaimFormPage> createState() => _ClaimFormPageState();
}

class _ClaimFormPageState extends ConsumerState<ClaimFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _proofController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _proofController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final result = await ref
        .read(claimsRepositoryProvider)
        .submitClaim(itemId: widget.item.id, proof: _proofController.text);

    setState(() => _isLoading = false);

    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message), backgroundColor: AppColors.danger),
        );
      },
      (claim) {
        // Refresh my claims
        ref.read(myClaimsProvider.notifier).fetchClaims();
        
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('Claim Submitted'),
            content: const Text(
                'Your claim has been submitted successfully. The item owner will review your proof and contact you if it matches.'),
            actions: [
              TextButton(
                onPressed: () {
                  context.pop(); // Close dialog
                  context.pop(); // Go back to item detail or home
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Claim Item'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Claiming: ${widget.item.title}',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              Text(
                'Please provide descriptive details or proof that this item belongs to you. '
                'For example, specific markings, serial numbers, or details about the location where you lost it.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDark ? AppColors.darkTextHint : AppColors.lightTextHint,
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _proofController,
                maxLines: 6,
                decoration: const InputDecoration(
                  hintText: 'Enter proof of ownership...',
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please provide some proof of ownership.';
                  }
                  if (value.length < 10) {
                    return 'Please provide more details.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submit,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Submit Claim'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
