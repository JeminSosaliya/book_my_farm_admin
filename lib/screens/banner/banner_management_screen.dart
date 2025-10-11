import 'package:book_my_farm_admin/providers/banner_provider.dart';
import 'package:book_my_farm_admin/utils/image_utils.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/banner.dart' as models;
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';

class BannerManagementScreen extends StatefulWidget {
  const BannerManagementScreen({super.key});

  @override
  State<BannerManagementScreen> createState() => _BannerManagementScreenState();
}

class _BannerManagementScreenState extends State<BannerManagementScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  bool _isActive = true;
  File? _imageFile;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((Duration _) {
      context.read<BannerProvider>().fetchBanners();
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      maxHeight: 1080,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() {
        _imageFile = File(image.path);
      });
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate() && _imageFile != null) {
      try {
        final models.Banner banner = models.Banner(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          title: _titleController.text,
          description: '',
          image: '',
          // status: _isActive ? 'active' : 'inactive',
          status: 'active',
          link: '',
          order: 0,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        if (_imageFile == null) {
          throw Exception('Please select an image');
        }

        final bool success = await context.read<BannerProvider>().addBanner(
          banner,
          imageFile: _imageFile!,
        );

        if (success && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Banner added successfully')),
          );
          _resetForm();
        } else if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Failed to add banner')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error: $e')));
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an image and fill all fields'),
        ),
      );
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    _titleController.clear();
    setState(() {
      _imageFile = null;
      _isActive = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Banner Management'),
        forceMaterialTransparency: true,
      ),
      body: Consumer<BannerProvider>(
        builder: (
          BuildContext context,
          BannerProvider bannerProvider,
          Widget? child,
        ) {
          if (bannerProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Add New Banner',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _titleController,
                            decoration: const InputDecoration(
                              labelText: 'Banner Title',
                              border: OutlineInputBorder(),
                            ),
                            validator: (String? value) {
                              if (value == null || value.isEmpty) {
                                return 'Please enter a title';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          InkWell(
                            onTap: _pickImage,
                            child: Container(
                              height: 200,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child:
                                  _imageFile != null
                                      ? ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.file(
                                          _imageFile!,
                                          fit: BoxFit.cover,
                                        ),
                                      )
                                      : const Center(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.add_photo_alternate,
                                              size: 48,
                                            ),
                                            SizedBox(height: 8),
                                            Text('Click to select image'),
                                          ],
                                        ),
                                      ),
                            ),
                          ),
                          // const SizedBox(height: 16),
                          // Row(
                          //   children: [
                          //     const Text('Active'),
                          //     Switch(
                          //       value: _isActive,
                          //       onChanged: (bool value) {
                          //         setState(() {
                          //           _isActive = value;
                          //         });
                          //       },
                          //     ),
                          //   ],
                          // ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: _submitForm,
                            child: const Text('Add Banner'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Banner List
                Text(
                  'Current Banners',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                bannerProvider.banners.isEmpty
                    ? Center(
                      child: Padding(
                        padding: EdgeInsets.all(
                          MediaQuery.of(context).size.height * 0.02,
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.image_outlined,
                              size: MediaQuery.of(context).size.width * 0.2,
                              color: Colors.grey.withOpacity(0.5),
                            ),
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.02,
                            ),
                            Text(
                              'No banners available',
                              style: Theme.of(
                                context,
                              ).textTheme.headlineSmall?.copyWith(
                                color: Colors.grey.withOpacity(0.9),
                                fontSize: 24,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: bannerProvider.banners.length,
                      itemBuilder: (BuildContext context, int index) {
                        final models.Banner banner =
                            bannerProvider.banners[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          child: Column(
                            children: [
                              CachedNetworkImage(
                                imageUrl: getGoogleDriveImageUrl(banner.image),
                                height: 200,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                placeholder:
                                    (BuildContext context, String url) =>
                                        Container(
                                          color: Colors.grey[300],
                                          child: const Center(
                                            child: CircularProgressIndicator(),
                                          ),
                                        ),
                                errorWidget: (
                                  BuildContext context,
                                  String url,
                                  Object error,
                                ) {
                                  print('Error loading image: $url - $error');
                                  return Container(
                                    color: Colors.grey[300],
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.error_outline,
                                          color:
                                              Theme.of(
                                                context,
                                              ).colorScheme.error,
                                          size: 32,
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Failed to load image',
                                          style: TextStyle(
                                            color:
                                                Theme.of(
                                                  context,
                                                ).colorScheme.error,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          banner.title,
                                          style:
                                              Theme.of(
                                                context,
                                              ).textTheme.titleMedium,
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete),
                                          onPressed: () async {
                                            final bool?
                                            confirm = await showDialog<bool>(
                                              context: context,
                                              builder:
                                                  (
                                                    BuildContext context,
                                                  ) => AlertDialog(
                                                    title: const Text(
                                                      'Delete Banner',
                                                    ),
                                                    content: const Text(
                                                      'Are you sure you want to delete this banner?',
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed:
                                                            () => Navigator.pop(
                                                              context,
                                                              false,
                                                            ),
                                                        child: const Text(
                                                          'Cancel',
                                                        ),
                                                      ),
                                                      TextButton(
                                                        onPressed:
                                                            () => Navigator.pop(
                                                              context,
                                                              true,
                                                            ),
                                                        child: const Text(
                                                          'Delete',
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                            );

                                            if (confirm == true && mounted) {
                                              final bool success =
                                                  await bannerProvider
                                                      .deleteBanner(banner.id);
                                              if (success && mounted) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      'Banner deleted successfully',
                                                    ),
                                                  ),
                                                );
                                              }
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                    // const SizedBox(height: 8),
                                    // Row(
                                    //   mainAxisAlignment:
                                    //       MainAxisAlignment.spaceBetween,
                                    //   children: [
                                    //     Text(
                                    //       'Status: ${banner.isActive ? 'Active' : 'Inactive'}',
                                    //       style: TextStyle(
                                    //         color:
                                    //             banner.isActive
                                    //                 ? Colors.green
                                    //                 : Colors.red,
                                    //       ),
                                    //     ),
                                    //     IconButton(
                                    //       icon: const Icon(Icons.delete),
                                    //       onPressed: () async {
                                    //         final bool?
                                    //         confirm = await showDialog<bool>(
                                    //           context: context,
                                    //           builder:
                                    //               (
                                    //                 BuildContext context,
                                    //               ) => AlertDialog(
                                    //                 title: const Text(
                                    //                   'Delete Banner',
                                    //                 ),
                                    //                 content: const Text(
                                    //                   'Are you sure you want to delete this banner?',
                                    //                 ),
                                    //                 actions: [
                                    //                   TextButton(
                                    //                     onPressed:
                                    //                         () => Navigator.pop(
                                    //                           context,
                                    //                           false,
                                    //                         ),
                                    //                     child: const Text('Cancel'),
                                    //                   ),
                                    //                   TextButton(
                                    //                     onPressed:
                                    //                         () => Navigator.pop(
                                    //                           context,
                                    //                           true,
                                    //                         ),
                                    //                     child: const Text('Delete'),
                                    //                   ),
                                    //                 ],
                                    //               ),
                                    //         );
                                    //
                                    //         if (confirm == true && mounted) {
                                    //           final bool success =
                                    //               await bannerProvider.deleteBanner(
                                    //                 banner.id,
                                    //               );
                                    //           if (success && mounted) {
                                    //             ScaffoldMessenger.of(
                                    //               context,
                                    //             ).showSnackBar(
                                    //               const SnackBar(
                                    //                 content: Text(
                                    //                   'Banner deleted successfully',
                                    //                 ),
                                    //               ),
                                    //             );
                                    //           }
                                    //         }
                                    //       },
                                    //     ),
                                    //   ],
                                    // ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
              ],
            ),
          );
        },
      ),
    );
  }
}
