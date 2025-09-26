import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../../models/farm.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'dart:developer';
import '../../providers/farm_provider.dart';

class AddFarmScreen extends StatefulWidget {
  final Farm? farm;

  const AddFarmScreen({super.key, this.farm});

  @override
  _AddFarmScreenState createState() => _AddFarmScreenState();
}

class _AddFarmScreenState extends State<AddFarmScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  int _currentStep = 0;
  bool _isLoading = false;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _normalPriceController = TextEditingController();
  final TextEditingController _holidayPriceController = TextEditingController();
  final TextEditingController _normalDepositController =
      TextEditingController();
  final TextEditingController _holidayDepositController =
      TextEditingController();
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _gatheringCapacityController =
      TextEditingController();
  final TextEditingController _sleepingCapacityController =
      TextEditingController();
  final TextEditingController _bedroomsController = TextEditingController();
  final TextEditingController _acBedroomsController = TextEditingController();
  final TextEditingController _capacityController = TextEditingController();
  final TextEditingController _securityDepositController =
      TextEditingController();
  final TextEditingController _ownerNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _zipCodeController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _normalDiscountController =
      TextEditingController();
  final TextEditingController _holidayDiscountController =
      TextEditingController();

  // Country, State, City selection variables
  String? _selectedCountry;
  String? _selectedState;
  String? _selectedCity;
  List<String> _availableStates = [];
  List<String> _availableCities = [];

  bool _validateForm() {
    final Map<String, String> fields = {
      'Farm Name': _nameController.text,
      'Description': _descriptionController.text,
      'Area (sq ft)': _areaController.text,
      'Normal Day Price': _normalPriceController.text,
      'Normal Day Discount': _normalDiscountController.text,
      'Normal Day Deposit': _normalDepositController.text,
      'Holiday Price': _holidayPriceController.text,
      'Holiday Discount': _holidayDiscountController.text,
      'Holiday Deposit': _holidayDepositController.text,
      'Gathering Capacity': _gatheringCapacityController.text,
      'Sleeping Capacity': _sleepingCapacityController.text,
      'Number of Bedrooms': _bedroomsController.text,
      'Number of AC Bedrooms': _acBedroomsController.text,
      'Total Capacity': _capacityController.text,
      'Owner Name': _ownerNameController.text,
      'Phone Number': _phoneController.text,
      'Email': _emailController.text,
      'Street Address': _streetController.text,
      'City': _cityController.text,
      'State': _stateController.text,
      'Country': _countryController.text,
      'ZIP Code': "123456",
      'Location': _locationController.text,
    };
    for (MapEntry<String, String> field in fields.entries) {
      if (field.value.isEmpty) {
        _showError('Please enter ${field.key}');
        return false;
      }
    }
    if (_selectedImages.isEmpty) {
      _showError('Please add at least one image');
      return false;
    }
    if (_selectedLocation == null) {
      _showError('Please select a location');
      return false;
    }
    return true;
  }

  GoogleMapController? _mapController;
  LatLng? _selectedLocation;
  Set<Marker> _markers = {};
  List<Map<String, dynamic>> _locationSuggestions = [];
  final String _googleApiKey = 'AIzaSyBdRPuueSVnNx8rHl0IEmppFePEmQc5ml4';
  final LatLng _defaultLatLng = const LatLng(20.5937, 78.9629);
  TimeOfDay _checkInTime = const TimeOfDay(hour: 6, minute: 0);
  TimeOfDay _checkOutTime = const TimeOfDay(hour: 17, minute: 0);
  String _selectedPropertyType = 'Farm House';
  final List<String> _propertyTypes = [
    'Farm House',
    'Villa',
    'Resort',
    'Cottage',
  ];
  final Map<String, bool> _selectedAmenities = {
    'Swimming Pool': false,
    'Garden': false,
    'Parking': false,
    'Kitchen': false,
    'WiFi': false,
    'AC': false,
    'TV': false,
    'Geyser': false,
    'Power Backup': false,
    'CCTV': false,
    'Caretaker': false,
    'Bonfire': false,
  };
  final Map<String, bool> _houseRules = {
    'couples': true,
    'pets': false,
    'nonVeg': true,
    'smoking': false,
    'decoration': true,
    'bachelors': true,
  };
  final List<File> _selectedImages = [];
  File? _selectedVideo;
  static const double _maxImageSize = 2 * 1024 * 1024;
  static const double _maxVideoSize = 10 * 1024 * 1024;

  bool get _isEditing => widget.farm != null;

  @override
  void initState() {
    super.initState();
    _countryController.text = 'India';
    _selectedCountry = 'India';
    if (_isEditing) {
      _populateFormWithFarmData();
    } else {
      // Get current location for new farms
      _getCurrentLocationForMap();
      // Load states for India by default
      _loadStatesForCountry('India');
    }
  }

  Future<void> _populateFormWithFarmData() async {
    final Farm farm = widget.farm!;
    _nameController.text = farm.name;
    _descriptionController.text = farm.description;
    _normalPriceController.text = farm.normalOriginalPrice.toString();
    _holidayPriceController.text = farm.normalOriginalPrice.toString();
    _normalDepositController.text = farm.normalDeposit.toString();
    _holidayDepositController.text = farm.holidayDeposit.toString();
    _areaController.text = farm.area.toString();
    _selectedPropertyType = farm.propertyType;
    _gatheringCapacityController.text = farm.gatheringCapacity.toString();
    _sleepingCapacityController.text = farm.sleepingCapacity.toString();
    _bedroomsController.text = farm.bedrooms.toString();
    _acBedroomsController.text = farm.acBedroom.toString();
    _capacityController.text = farm.capacity.toString();
    _ownerNameController.text = farm.ownerName ?? '';
    final List<String> checkInParts = farm.checkInTime.split(':');
    _checkInTime = TimeOfDay(
      hour: int.parse(checkInParts[0]),
      minute: int.parse(checkInParts[1]),
    );
    final List<String> checkOutParts = farm.checkOutTime.split(':');
    _checkOutTime = TimeOfDay(
      hour: int.parse(checkOutParts[0]),
      minute: int.parse(checkOutParts[1]),
    );
    _selectedAmenities.updateAll((String key, bool value) => false);
    for (String amenity in farm.amenities) {
      if (_selectedAmenities.containsKey(amenity)) {
        _selectedAmenities[amenity] = true;
      }
    }

    _phoneController.text = farm.contact.phone ?? '';
    _emailController.text = farm.contact.email ?? '';
    _streetController.text = farm.address.street;
    _cityController.text = farm.address.city;
    _stateController.text = farm.address.state;
    _countryController.text = farm.address.country;
    _zipCodeController.text = farm.address.zipCode;
    
    // Set dropdown values
    _selectedCountry = farm.address.country;
    _selectedState = farm.address.state;
    _selectedCity = farm.address.city;
    
    // Load states and cities for the selected country and state
    _loadStatesForCountry(farm.address.country);
    _loadCitiesForState(farm.address.country, farm.address.state);
    _selectedLocation = LatLng(farm.location.latitude, farm.location.longitude);
    _updateMarker();

    // Reset house rules to default values first
    _houseRules.updateAll((String key, bool value) => false);

    // Then set the values from farm
    _houseRules['couples'] = farm.houseRules.couples;
    _houseRules['pets'] = farm.houseRules.pets;
    _houseRules['nonVeg'] = farm.houseRules.nonVeg;
    _houseRules['smoking'] = farm.houseRules.smoking;
    _houseRules['decoration'] = farm.houseRules.decoration;
    _houseRules['bachelors'] = farm.houseRules.bachelors;
  }

  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _normalPriceController.dispose();
    _holidayPriceController.dispose();
    _normalDepositController.dispose();
    _holidayDepositController.dispose();
    _areaController.dispose();
    _gatheringCapacityController.dispose();
    _sleepingCapacityController.dispose();
    _bedroomsController.dispose();
    _acBedroomsController.dispose();
    _capacityController.dispose();
    _securityDepositController.dispose();
    _ownerNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _zipCodeController.dispose();
    _locationController.dispose();
    _normalDiscountController.dispose();
    _holidayDiscountController.dispose();
    _mapController?.dispose();
    super.dispose();
  }

  void _goToNextStep() {
    if (_currentStep < 4) {
      setState(() {
        _currentStep++;
      });
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goToPreviousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
      _scrollController.animateTo(
        0.0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        forceMaterialTransparency: true,
        title: Text(_isEditing ? 'Edit Farm' : 'Add New Farm'),
      ),
      body:
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : Form(
                key: _formKey,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      color: Colors.grey[100],
                      child: Row(
                        children: [
                          for (int i = 0; i < 5; i++)
                            Expanded(
                              child: Container(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                child: Column(
                                  children: [
                                    Container(
                                      height: 4,
                                      decoration: BoxDecoration(
                                        color:
                                            i <= _currentStep
                                                ? Theme.of(context).primaryColor
                                                : Colors.grey[300],
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _getStepTitle(i),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color:
                                            i == _currentStep
                                                ? Theme.of(context).primaryColor
                                                : Colors.grey[600],
                                        fontWeight:
                                            i == _currentStep
                                                ? FontWeight.bold
                                                : FontWeight.normal,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Step content
                    Expanded(
                      child: SingleChildScrollView(
                        controller:
                            _scrollController, // Attach ScrollController
                        padding: const EdgeInsets.all(16),
                        child: _buildCurrentStep(),
                      ),
                    ),
                    // Navigation buttons
                    _buildNavigationButtons(),
                  ],
                ),
              ),
    );
  }

  String _getStepTitle(int step) {
    switch (step) {
      case 0:
        return 'Basic Info';
      case 1:
        return 'Pricing';
      case 2:
        return 'Features';
      case 3:
        return 'Contact';
      case 4:
        return 'Media';
      default:
        return '';
    }
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildBasicInfoStep();
      case 1:
        return _buildCapacityPricingStep();
      case 2:
        return _buildAmenitiesRulesStep();
      case 3:
        return _buildContactAddressStep();
      case 4:
        return _buildLocationImagesStep();
      default:
        return Container();
    }
  }

  Widget _buildNavigationButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (_currentStep > 0)
            TextButton.icon(
              onPressed: _goToPreviousStep,
              icon: const Icon(Icons.arrow_back),
              label: const Text('Previous'),
            )
          else
            const SizedBox.shrink(),
          ElevatedButton.icon(
            onPressed: _currentStep < 4 ? _goToNextStep : _submitFarm,
            icon: Icon(_currentStep < 4 ? Icons.arrow_forward : Icons.check),
            label: Text(_currentStep < 4 ? 'Next' : 'Submit'),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    IconData? icon,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              label,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
        TextFormField(
          controller: controller,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: icon != null ? Icon(icon) : null,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: Theme.of(context).primaryColor,
                width: 2,
              ),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(16),
          ),
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildTimePickerField({
    required String label,
    required TimeOfDay time,
    required Function(TimeOfDay) onTimeSelected,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
        InkWell(
          onTap: () async {
            final TimeOfDay? pickedTime = await showTimePicker(
              context: context,
              initialTime: time,
              builder: (BuildContext context, Widget? child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: Theme.of(context).colorScheme.copyWith(
                      primary: Theme.of(context).primaryColor,
                    ),
                  ),
                  child: child!,
                );
              },
            );
            if (pickedTime != null && pickedTime != time) {
              onTimeSelected(pickedTime);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: Theme.of(context).primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Text(
                  time.format(context),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Icon(
                  Icons.access_time,
                  color: Colors.grey[600],
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCountryStateCityDropdowns() {
    return Column(
      children: [
        // Country Dropdown
        _buildDropdownField(
          label: 'Country',
          value: _selectedCountry,
          items: _getCountries(),
          onChanged: (String? value) {
            setState(() {
              _selectedCountry = value;
              _countryController.text = value ?? '';
              // Reset state and city when country changes
              _selectedState = null;
              _selectedCity = null;
              _stateController.text = '';
              _cityController.text = '';
              _availableStates.clear();
              _availableCities.clear();
              // Load states for selected country
              if (value != null) {
                _loadStatesForCountry(value);
              }
            });
          },
          icon: Icons.public,
        ),
        const SizedBox(height: 16),
        // State Dropdown
        _buildDropdownField(
          label: 'State',
          value: _selectedState,
          items: _availableStates,
          onChanged: _selectedCountry == null ? null : (String? value) {
            setState(() {
              _selectedState = value;
              _stateController.text = value ?? '';
              // Reset city when state changes
              _selectedCity = null;
              _cityController.text = '';
              _availableCities.clear();
              // Load cities for selected state
              if (value != null && _selectedCountry != null) {
                _loadCitiesForState(_selectedCountry!, value);
              }
            });
          },
          icon: Icons.location_city,
          enabled: _selectedCountry != null,
        ),
        const SizedBox(height: 16),
        // City Dropdown
        _buildDropdownField(
          label: 'City',
          value: _selectedCity,
          items: _availableCities,
          onChanged: _selectedState == null ? null : (String? value) {
            setState(() {
              _selectedCity = value;
              _cityController.text = value ?? '';
            });
          },
          icon: Icons.location_on,
          enabled: _selectedState != null,
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required Function(String?)? onChanged,
    required IconData icon,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
            color: enabled ? Colors.white : Colors.grey[100],
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton2<String>(
              value: value,
              isExpanded: true,
              hint: Row(
                children: [
                  Icon(
                    icon,
                    color: enabled ? Theme.of(context).primaryColor : Colors.grey[400],
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Select $label',
                    style: TextStyle(
                      color: enabled ? Colors.grey[600] : Colors.grey[400],
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              items: items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      item,
                      style: const TextStyle(fontSize: 16),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                );
              }).toList(),
              onChanged: enabled ? onChanged : null,
              buttonStyleData: ButtonStyleData(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: enabled ? Colors.white : Colors.grey[100],
                ),
              ),
              dropdownStyleData: DropdownStyleData(
                maxHeight: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
              menuItemStyleData: const MenuItemStyleData(
                padding: EdgeInsets.symmetric(horizontal: 16),
              ),
              iconStyleData: IconStyleData(
                icon: Icon(
                  Icons.arrow_drop_down,
                  color: enabled ? Colors.grey[600] : Colors.grey[400],
                  size: 24,
                ),
                iconEnabledColor: enabled ? Colors.grey[600] : Colors.grey[400],
                iconDisabledColor: Colors.grey[400],
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<String> _getCountries() {
    return ['India'];
  }

  void _loadStatesForCountry(String country) {
    if (country == 'India') {
      _availableStates = [
        // States
        'Andhra Pradesh',
        'Arunachal Pradesh',
        'Assam',
        'Bihar',
        'Chhattisgarh',
        'Goa',
        'Gujarat',
        'Haryana',
        'Himachal Pradesh',
        'Jharkhand',
        'Karnataka',
        'Kerala',
        'Madhya Pradesh',
        'Maharashtra',
        'Manipur',
        'Meghalaya',
        'Mizoram',
        'Nagaland',
        'Odisha',
        'Punjab',
        'Rajasthan',
        'Sikkim',
        'Tamil Nadu',
        'Telangana',
        'Tripura',
        'Uttar Pradesh',
        'Uttarakhand',
        'West Bengal',
        // Union Territories
        'Andaman and Nicobar Islands',
        'Chandigarh',
        'Dadra and Nagar Haveli and Daman and Diu',
        'Delhi',
        'Jammu and Kashmir',
        'Ladakh',
        'Lakshadweep',
        'Puducherry',
      ];
    } else {
      _availableStates = [];
    }
  }

  void _loadCitiesForState(String country, String state) {
    if (country == 'India') {
      switch (state) {
        case 'Andhra Pradesh':
          _availableCities = [
            'Visakhapatnam', 'Vijayawada', 'Guntur', 'Nellore', 'Kurnool',
            'Rajahmundry', 'Tirupati', 'Kadapa', 'Anantapur', 'Chittoor',
            'Eluru', 'Ongole', 'Nandyal', 'Machilipatnam', 'Adoni',
            'Tenali', 'Chilakaluripet', 'Proddatur', 'Hindupur', 'Madanapalle'
          ];
          break;
        case 'Arunachal Pradesh':
          _availableCities = [
            'Itanagar', 'Naharlagun', 'Pasighat', 'Tezpur', 'Dibrugarh',
            'Tinsukia', 'Jorhat', 'Bongaigaon', 'Dhubri', 'Diphu',
            'North Lakhimpur', 'Tezpur', 'Nagaon', 'Barpeta', 'Guwahati'
          ];
          break;
        case 'Assam':
          _availableCities = [
            'Guwahati', 'Silchar', 'Dibrugarh', 'Jorhat', 'Nagaon',
            'Tinsukia', 'Tezpur', 'Bongaigaon', 'Dhubri', 'Diphu',
            'North Lakhimpur', 'Barpeta', 'Goalpara', 'Sivasagar', 'Karimganj'
          ];
          break;
        case 'Bihar':
          _availableCities = [
            'Patna', 'Gaya', 'Bhagalpur', 'Muzaffarpur', 'Darbhanga',
            'Purnia', 'Arrah', 'Begusarai', 'Katihar', 'Munger',
            'Chhapra', 'Bettiah', 'Saharsa', 'Sasaram', 'Hajipur'
          ];
          break;
        case 'Chhattisgarh':
          _availableCities = [
            'Raipur', 'Bhilai', 'Bilaspur', 'Korba', 'Rajnandgaon',
            'Durg', 'Raigarh', 'Jagdalpur', 'Ambikapur', 'Chirmiri',
            'Dhamtari', 'Mahasamund', 'Kawardha', 'Janjgir', 'Kanker'
          ];
          break;
        case 'Goa':
          _availableCities = [
            'Panaji', 'Margao', 'Vasco da Gama', 'Mapusa', 'Ponda',
            'Bicholim', 'Curchorem', 'Sanquelim', 'Quepem', 'Canacona'
          ];
          break;
        case 'Gujarat':
          _availableCities = [
            'Ahmedabad', 'Surat', 'Vadodara', 'Rajkot', 'Bhavnagar',
            'Jamnagar', 'Junagadh', 'Gandhinagar', 'Nadiad', 'Morbi',
            'Surendranagar', 'Bharuch', 'Anand', 'Navsari', 'Valsad',
            'Palanpur', 'Veraval', 'Porbandar', 'Godhra', 'Himmatnagar'
          ];
          break;
        case 'Haryana':
          _availableCities = [
            'Gurgaon', 'Faridabad', 'Panipat', 'Ambala', 'Yamunanagar',
            'Rohtak', 'Hisar', 'Karnal', 'Sonipat', 'Panchkula',
            'Sirsa', 'Bhiwani', 'Kaithal', 'Rewari', 'Jind'
          ];
          break;
        case 'Himachal Pradesh':
          _availableCities = [
            'Shimla', 'Dharamshala', 'Solan', 'Mandi', 'Palampur',
            'Una', 'Chamba', 'Nahan', 'Baddi', 'Parwanoo',
            'Kullu', 'Manali', 'Kangra', 'Hamirpur', 'Bilaspur'
          ];
          break;
        case 'Jharkhand':
          _availableCities = [
            'Ranchi', 'Jamshedpur', 'Dhanbad', 'Bokaro', 'Deoghar',
            'Phusro', 'Hazaribagh', 'Giridih', 'Ramgarh', 'Medininagar',
            'Chirkunda', 'Gumia', 'Mango', 'Adityapur', 'Sahibganj'
          ];
          break;
        case 'Karnataka':
          _availableCities = [
            'Bangalore', 'Mysore', 'Hubli', 'Mangalore', 'Belgaum',
            'Gulbarga', 'Davanagere', 'Bellary', 'Bijapur', 'Shimoga',
            'Tumkur', 'Raichur', 'Bidar', 'Hospet', 'Hassan',
            'Gadag', 'Udupi', 'Chitradurga', 'Kolar', 'Mandya'
          ];
          break;
        case 'Kerala':
          _availableCities = [
            'Thiruvananthapuram', 'Kochi', 'Kozhikode', 'Thrissur', 'Kollam',
            'Palakkad', 'Malappuram', 'Kannur', 'Kasaragod', 'Alappuzha',
            'Pathanamthitta', 'Kottayam', 'Idukki', 'Wayanad', 'Ernakulam'
          ];
          break;
        case 'Madhya Pradesh':
          _availableCities = [
            'Bhopal', 'Indore', 'Gwalior', 'Jabalpur', 'Ujjain',
            'Sagar', 'Dewas', 'Satna', 'Ratlam', 'Rewa',
            'Murwara', 'Singrauli', 'Burhanpur', 'Khandwa', 'Chhindwara',
            'Morena', 'Bhind', 'Guna', 'Shivpuri', 'Vidisha'
          ];
          break;
        case 'Maharashtra':
          _availableCities = [
            'Mumbai', 'Pune', 'Nagpur', 'Nashik', 'Aurangabad',
            'Solapur', 'Amravati', 'Kolhapur', 'Sangli', 'Malegaon',
            'Latur', 'Dhule', 'Ahmednagar', 'Chandrapur', 'Parbhani',
            'Ichalkaranji', 'Jalgaon', 'Bhusawal', 'Panvel', 'Ulhasnagar',
            'Lonavla', 'Satara', 'Beed', 'Yavatmal', 'Kamptee'
          ];
          break;
        case 'Manipur':
          _availableCities = [
            'Imphal', 'Thoubal', 'Bishnupur', 'Churachandpur', 'Ukhrul',
            'Senapati', 'Tamenglong', 'Chandel', 'Jiribam', 'Kakching'
          ];
          break;
        case 'Meghalaya':
          _availableCities = [
            'Shillong', 'Tura', 'Jowai', 'Nongstoin', 'Baghmara',
            'Williamnagar', 'Nongpoh', 'Mairang', 'Mawkyrwat', 'Resubelpara'
          ];
          break;
        case 'Mizoram':
          _availableCities = [
            'Aizawl', 'Lunglei', 'Saiha', 'Champhai', 'Kolasib',
            'Serchhip', 'Mamit', 'Lawngtlai', 'Saitual', 'Hnahthial'
          ];
          break;
        case 'Nagaland':
          _availableCities = [
            'Kohima', 'Dimapur', 'Mokokchung', 'Tuensang', 'Wokha',
            'Mon', 'Phek', 'Zunheboto', 'Kiphire', 'Longleng',
            'Peren', 'Noklak'
          ];
          break;
        case 'Odisha':
          _availableCities = [
            'Bhubaneswar', 'Cuttack', 'Rourkela', 'Berhampur', 'Sambalpur',
            'Puri', 'Balasore', 'Bhadrak', 'Baripada', 'Jharsuguda',
            'Bargarh', 'Kendujhar', 'Baleshwar', 'Dhenkanal', 'Angul'
          ];
          break;
        case 'Punjab':
          _availableCities = [
            'Ludhiana', 'Amritsar', 'Jalandhar', 'Patiala', 'Bathinda',
            'Mohali', 'Batala', 'Pathankot', 'Moga', 'Abohar',
            'Malerkotla', 'Khanna', 'Phagwara', 'Muktsar', 'Barnala'
          ];
          break;
        case 'Rajasthan':
          _availableCities = [
            'Jaipur', 'Jodhpur', 'Udaipur', 'Kota', 'Bikaner',
            'Ajmer', 'Bharatpur', 'Alwar', 'Bhilwara', 'Ganganagar',
            'Kishangarh', 'Beawar', 'Sikar', 'Pali', 'Hanumangarh',
            'Chittorgarh', 'Tonk', 'Jhunjhunu', 'Baran', 'Dholpur'
          ];
          break;
        case 'Sikkim':
          _availableCities = [
            'Gangtok', 'Namchi', 'Mangan', 'Gyalshing', 'Ravangla',
            'Singtam', 'Rangpo', 'Jorethang', 'Pelling', 'Lachen'
          ];
          break;
        case 'Tamil Nadu':
          _availableCities = [
            'Chennai', 'Coimbatore', 'Madurai', 'Tiruchirappalli', 'Salem',
            'Tirunelveli', 'Tiruppur', 'Erode', 'Vellore', 'Thoothukkudi',
            'Dindigul', 'Thanjavur', 'Ranipet', 'Sivakasi', 'Karur',
            'Udhagamandalam', 'Hosur', 'Nagercoil', 'Kanchipuram', 'Cuddalore'
          ];
          break;
        case 'Telangana':
          _availableCities = [
            'Hyderabad', 'Warangal', 'Nizamabad', 'Khammam', 'Karimnagar',
            'Ramagundam', 'Mahbubnagar', 'Nalgonda', 'Adilabad', 'Suryapet',
            'Miryalaguda', 'Tadepalligudem', 'Kadapa', 'Sangareddy', 'Nirmal'
          ];
          break;
        case 'Tripura':
          _availableCities = [
            'Agartala', 'Dharmanagar', 'Udaipur', 'Ambassa', 'Kailashahar',
            'Belonia', 'Khowai', 'Teliamura', 'Sabroom', 'Amarpur'
          ];
          break;
        case 'Uttar Pradesh':
          _availableCities = [
            'Lucknow', 'Kanpur', 'Ghaziabad', 'Agra', 'Meerut',
            'Varanasi', 'Allahabad', 'Bareilly', 'Aligarh', 'Moradabad',
            'Saharanpur', 'Gorakhpur', 'Firozabad', 'Jhansi', 'Muzaffarnagar',
            'Mathura', 'Shahjahanpur', 'Rampur', 'Modinagar', 'Hapur'
          ];
          break;
        case 'Uttarakhand':
          _availableCities = [
            'Dehradun', 'Haridwar', 'Roorkee', 'Kashipur', 'Rudrapur',
            'Haldwani', 'Rishikesh', 'Ramnagar', 'Pithoragarh', 'Manglaur',
            'Nainital', 'Mussoorie', 'Almora', 'Bageshwar', 'Champawat'
          ];
          break;
        case 'West Bengal':
          _availableCities = [
            'Kolkata', 'Asansol', 'Siliguri', 'Durgapur', 'Bardhaman',
            'Malda', 'Bahraich', 'Habra', 'Kharagpur', 'Shantipur',
            'Dankuni', 'Dhulian', 'Ranaghat', 'Haldia', 'Raiganj',
            'Krishnanagar', 'Nabadwip', 'Medinipur', 'Jalpaiguri', 'Balurghat'
          ];
          break;
        // Union Territories
        case 'Andaman and Nicobar Islands':
          _availableCities = [
            'Port Blair', 'Diglipur', 'Mayabunder', 'Rangat', 'Car Nicobar',
            'Nancowry', 'Katchal', 'Campbell Bay', 'Hut Bay', 'Long Island'
          ];
          break;
        case 'Chandigarh':
          _availableCities = ['Chandigarh', 'Manimajra', 'Daria', 'Kaimbwala', 'Kharar'];
          break;
        case 'Dadra and Nagar Haveli and Daman and Diu':
          _availableCities = [
            'Silvassa', 'Daman', 'Diu', 'Naroli', 'Masat',
            'Amli', 'Khanvel', 'Dadra', 'Kachigam', 'Rakholi'
          ];
          break;
        case 'Delhi':
          _availableCities = [
            'New Delhi', 'Central Delhi', 'North Delhi', 'South Delhi', 'East Delhi',
            'West Delhi', 'North East Delhi', 'North West Delhi', 'South East Delhi', 'South West Delhi',
            'Shahdara', 'Karol Bagh', 'Paharganj', 'Connaught Place', 'Lajpat Nagar'
          ];
          break;
        case 'Jammu and Kashmir':
          _availableCities = [
            'Srinagar', 'Jammu', 'Anantnag', 'Baramulla', 'Sopore',
            'Kathua', 'Udhampur', 'Punch', 'Rajauri', 'Kishtwar',
            'Doda', 'Ramban', 'Reasi', 'Samba', 'Ganderbal'
          ];
          break;
        case 'Ladakh':
          _availableCities = [
            'Leh', 'Kargil', 'Drass', 'Nubra', 'Zanskar',
            'Changthang', 'Suru Valley', 'Aryan Valley', 'Dah Hanu', 'Turtuk'
          ];
          break;
        case 'Lakshadweep':
          _availableCities = [
            'Kavaratti', 'Agatti', 'Amini', 'Andrott', 'Bitra',
            'Chetlat', 'Kadmat', 'Kalpeni', 'Kiltan', 'Minicoy'
          ];
          break;
        case 'Puducherry':
          _availableCities = [
            'Puducherry', 'Karaikal', 'Mahe', 'Yanam', 'Ozhukarai',
            'Villianur', 'Bahour', 'Nettapakkam', 'Ariyankuppam', 'Mannadipet'
          ];
          break;
        default:
          _availableCities = [];
      }
    } else {
      _availableCities = [];
    }
  }

  Widget _buildBasicInfoStep() {
    print("name : ${_nameController.text}");
    print("description : ${_descriptionController.text}");
    print("area : ${_areaController.text}");

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Basic Information',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        _buildTextField(
          controller: _nameController,
          label: 'Farm Name',
          hint: 'Enter farm name',
          icon: Icons.home,
          validator:
              (String? value) =>
                  value?.isEmpty ?? true ? 'Please enter farm name' : null,
        ),
        const SizedBox(height: 24),
        _buildTextField(
          controller: _descriptionController,
          label: 'Description',
          hint: 'Describe your farm',
          maxLines: 4,
          validator:
              (String? value) =>
                  value?.isEmpty ?? true ? 'Please enter description' : null,
        ),
        const SizedBox(height: 24),
        _buildTextField(
          controller: _areaController,
          label: 'Area (sq ft)',
          hint: 'Enter property area in square feet',
          icon: Icons.square_foot,
          keyboardType: TextInputType.number,
          validator:
              (String? value) =>
                  value?.isEmpty ?? true ? 'Please enter area' : null,
        ),
        const SizedBox(height: 24),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Property Type',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedPropertyType,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: Theme.of(context).primaryColor,
                    width: 2,
                  ),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.all(16),
              ),
              items:
                  _propertyTypes.map((String type) {
                    return DropdownMenuItem(value: type, child: Text(type));
                  }).toList(),
              onChanged: (String? value) {
                setState(() {
                  _selectedPropertyType = value!;
                });
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCapacityPricingStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Pricing & Capacity',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        _buildPricingCard(
          title: 'Normal Days Pricing',
          priceController: _normalPriceController,
          depositController: _normalDepositController,
          discountController: _normalDiscountController,
        ),
        const SizedBox(height: 16),
        _buildPricingCard(
          title: 'Holiday Pricing',
          priceController: _holidayPriceController,
          depositController: _holidayDepositController,
          discountController: _holidayDiscountController,
        ),
        const SizedBox(height: 24),
        _buildCapacitySection(),
      ],
    );
  }

  Widget _buildPricingCard({
    required String title,
    required TextEditingController priceController,
    required TextEditingController depositController,
    required TextEditingController discountController,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: _buildTextField(
                  controller: priceController,
                  label: 'Price per Day',
                  hint: 'Enter price',
                  icon: Icons.currency_rupee,
                  keyboardType: TextInputType.number,
                  validator:
                      (value) =>
                          value?.isEmpty ?? true ? 'Please enter price' : null,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTextField(
                  controller: discountController,
                  label: 'Discount %',
                  hint: 'Enter %',
                  icon: Icons.percent,
                  keyboardType: TextInputType.number,
                  validator: (String? value) {
                    if (value?.isEmpty ?? true) return 'Required';
                    final double? discount = double.tryParse(value!);
                    if (discount == null) return 'Invalid';
                    if (discount < 0 || discount > 100) return '0-100';
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: depositController,
            label: 'Security Deposit',
            hint: 'Enter deposit',
            icon: Icons.security,
            keyboardType: TextInputType.number,
          ),
          if (priceController.text.isNotEmpty &&
              discountController.text.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Discounted Price: ₹${_calculateDiscountedPrice(priceController.text, discountController.text)}',
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _calculateDiscountedPrice(String price, String discountPercent) {
    try {
      final double originalPrice = double.parse(price);
      final double discount = double.parse(discountPercent);
      final double discountedPrice = originalPrice * (1 - discount / 100);
      return discountedPrice.toStringAsFixed(2);
    } catch (e) {
      return '0.00';
    }
  }

  Widget _buildCapacitySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Capacity Details',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: _gatheringCapacityController,
                label: 'Gathering',
                hint: 'Max people',
                icon: Icons.groups,
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildTextField(
                controller: _sleepingCapacityController,
                label: 'Sleeping',
                hint: 'Max people',
                icon: Icons.bed,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildTextField(
                controller: _bedroomsController,
                label: 'Bedrooms',
                hint: 'Number of bedrooms',
                icon: Icons.bedroom_parent,
                keyboardType: TextInputType.number,
                validator:
                    (String? value) =>
                        value?.isEmpty ?? true
                            ? 'Please enter number of bedrooms'
                            : null,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildTextField(
                controller: _acBedroomsController,
                label: 'AC Bedrooms',
                hint: 'Number of AC bedrooms',
                icon: Icons.bedroom_parent,
                keyboardType: TextInputType.number,
                validator:
                    (String? value) =>
                        value?.isEmpty ?? true
                            ? 'Please enter number of bedrooms'
                            : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _capacityController,
          label: 'Total Capacity',
          hint: 'Maximum total capacity',
          icon: Icons.people,
          keyboardType: TextInputType.number,
          validator:
              (String? value) =>
                  value?.isEmpty ?? true ? 'Please enter total capacity' : null,
        ),
      ],
    );
  }

  Widget _buildAmenitiesRulesStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Amenities & Rules',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        _buildAmenitiesSection(),
        const SizedBox(height: 24),
        _buildHouseRulesSection(),
      ],
    );
  }

  Widget _buildAmenitiesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Amenities',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children:
              _selectedAmenities.entries.map((MapEntry<String, bool> entry) {
                return FilterChip(
                  label: Text(entry.key),
                  selected: entry.value,
                  onSelected: (bool selected) {
                    setState(() {
                      _selectedAmenities[entry.key] = selected;
                    });
                  },
                  selectedColor: Theme.of(context).colorScheme.primaryContainer,
                  checkmarkColor:
                      Theme.of(context).colorScheme.onPrimaryContainer,
                  labelStyle: TextStyle(
                    color:
                        entry.value
                            ? Theme.of(context).colorScheme.onPrimaryContainer
                            : Theme.of(context).colorScheme.onSurface,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(
                      color:
                          entry.value
                              ? Theme.of(context).colorScheme.primary
                              : Colors.grey.shade300,
                    ),
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }

  Widget _buildHouseRulesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'House Rules',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children:
                _houseRules.entries.map((MapEntry<String, bool> entry) {
                  return Container(
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: Colors.grey.shade200,
                          width: 1,
                        ),
                      ),
                    ),
                    child: SwitchListTile(
                      title: Text(
                        _formatRuleName(entry.key),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      value: entry.value,
                      onChanged: (bool value) {
                        setState(() {
                          _houseRules[entry.key] = value;
                        });
                      },
                      secondary: Icon(
                        _getRuleIcon(entry.key),
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      activeColor: Theme.of(context).colorScheme.primary,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                  );
                }).toList(),
          ),
        ),
      ],
    );
  }

  String _formatRuleName(String key) {
    switch (key) {
      case 'couples':
        return 'Couples Allowed';
      case 'pets':
        return 'Pets Allowed';
      case 'nonVeg':
        return 'Non-Veg Food Allowed';
      case 'smoking':
        return 'Smoking Allowed';
      case 'decoration':
        return 'Decoration Allowed';
      case 'bachelors':
        return 'Bachelors Allowed';
      default:
        return key;
    }
  }

  IconData _getRuleIcon(String key) {
    switch (key) {
      case 'couples':
        return Icons.favorite;
      case 'pets':
        return Icons.pets;
      case 'nonVeg':
        return Icons.restaurant;
      case 'smoking':
        return Icons.smoking_rooms;
      case 'decoration':
        return Icons.celebration;
      case 'bachelors':
        return Icons.groups;
      default:
        return Icons.check_circle;
    }
  }

  Widget _buildContactAddressStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Contact Information',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        _buildTextField(
          controller: _ownerNameController,
          label: 'Owner Name',
          hint: 'Enter owner name',
          icon: Icons.person,
          validator:
              (String? value) =>
                  value?.isEmpty ?? true ? 'Please enter owner name' : null,
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _phoneController,
          label: 'Phone Number',
          hint: 'Enter contact number',
          icon: Icons.phone,
          keyboardType: TextInputType.phone,
          validator: (String? value) {
            if (value == null || value.isEmpty) {
              return 'Phone number is required';
            }
            if (value.length != 10) {
              return 'Phone number must be exactly 10 digits';
            }
            if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
              return 'Phone number must contain only digits';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _emailController,
          label: 'Email Address',
          hint: 'Enter email address',
          icon: Icons.email,
          keyboardType: TextInputType.emailAddress,
          validator: (String? value) {
            if (value == null || value.isEmpty) {
              return 'Email is required';
            }
            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
              return 'Please enter a valid email';
            }
            return null;
          },
        ),
        const SizedBox(height: 24),
        const Text(
          'Check-in & Check-out Times',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildTimePickerField(
                label: 'Check-in Time',
                time: _checkInTime,
                onTimeSelected: (TimeOfDay time) {
                  setState(() {
                    _checkInTime = time;
                  });
                },
                icon: Icons.login,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildTimePickerField(
                label: 'Check-out Time',
                time: _checkOutTime,
                onTimeSelected: (TimeOfDay time) {
                  setState(() {
                    _checkOutTime = time;
                  });
                },
                icon: Icons.logout,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Text(
          'Address Details',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        _buildTextField(
          controller: _streetController,
          label: 'Street Address',
          hint: 'Enter street address',
          icon: Icons.home,
        ),
        const SizedBox(height: 16),
        _buildCountryStateCityDropdowns(),
      ],
    );
  }

  Widget _buildLocationImagesStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Location & Media',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 24),
        _buildLocationSection(),
        const SizedBox(height: 32),
        _buildImagesSection(),
        const SizedBox(height: 32),
        _buildVideoSection(),
      ],
    );
  }

  Widget _buildLocationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: Text(
            'Location',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 8.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _locationController,
                        label: 'Search Location',
                        hint: 'Enter address to search',
                        icon: Icons.search,
                        onChanged: _searchLocation,
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _getCurrentLocation,
                      icon: const Icon(Icons.my_location, size: 20),
                      label: const Text('Current'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        backgroundColor: Theme.of(context).canvasColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 5,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 300,
                child:
                    _locationSuggestions.isNotEmpty
                        ? ListView.builder(
                          itemCount: _locationSuggestions.length,
                          itemBuilder: (BuildContext context, int index) {
                            final Map<String, dynamic> suggestion =
                                _locationSuggestions[index];
                            return ListTile(
                              leading: const Icon(Icons.location_on),
                              title: Text(suggestion['name']),
                              subtitle: Text(suggestion['formatted_address']),
                              onTap:
                                  () =>
                                      _selectLocationFromSuggestion(suggestion),
                            );
                          },
                        )
                        : GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: _selectedLocation ?? _defaultLatLng,
                            zoom: 5,
                          ),
                          markers: _markers,
                          onMapCreated: (GoogleMapController controller) {
                            _mapController = controller;
                          },
                        ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildImagesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: Text(
            'Farm Images',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_selectedImages.isEmpty)
          InkWell(
            onTap: _pickImages,
            child: Container(
              height: 200,
              margin: const EdgeInsets.symmetric(horizontal: 8.0),
              // Adding margin for spacing
              decoration: BoxDecoration(
                color: Colors.blueGrey[50],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.blueGrey[300]!),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add_photo_alternate,
                      size: 48,
                      color: Colors.blueGrey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Click to add images',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.blueGrey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Supported formats: JPG, PNG',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blueGrey[500],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          Column(
            children: [
              Container(
                height: 120,
                margin: const EdgeInsets.symmetric(horizontal: 16.0),
                // Adding margin for spacing
                decoration: BoxDecoration(
                  color: Colors.blueGrey[50],
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _selectedImages.length + 1,
                  itemBuilder: (BuildContext context, int index) {
                    if (index == _selectedImages.length) {
                      return Padding(
                        padding: const EdgeInsets.all(8),
                        child: InkWell(
                          onTap: _pickImages,
                          child: Container(
                            width: 104,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.blueGrey[300]!),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 10,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate,
                                  size: 32,
                                  color: Colors.blueGrey[400],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Add More',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.blueGrey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }
                    return Padding(
                      padding: const EdgeInsets.all(8),
                      child: Stack(
                        children: [
                          Container(
                            width: 104,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                _selectedImages[index],
                                height: 104,
                                width: 104,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned(
                            right: 4,
                            top: 4,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.5),
                                shape: BoxShape.circle,
                              ),
                              child: IconButton(
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 16,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 24,
                                  minHeight: 24,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _selectedImages.removeAt(index);
                                  });
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${_selectedImages.length}/10 images selected',
                style: TextStyle(fontSize: 12, color: Colors.blueGrey[600]),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildVideoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8.0),
          child: Text(
            'Farm Video',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_selectedVideo == null)
          InkWell(
            onTap: _pickVideo,
            child: Container(
              height: 160,
              margin: const EdgeInsets.symmetric(horizontal: 8.0),
              // Adding margin for spacing
              decoration: BoxDecoration(
                color: Colors.blueGrey[50],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.blueGrey[300]!),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.video_library,
                      size: 48,
                      color: Colors.blueGrey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Click to add video',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.blueGrey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Supported format: MP4',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blueGrey[500],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          Stack(
            children: [
              Container(
                height: 160,
                margin: const EdgeInsets.symmetric(horizontal: 16.0),
                // Adding margin for spacing
                decoration: BoxDecoration(
                  color: Colors.blueGrey[50],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.blueGrey[300]!),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.video_file,
                      size: 48,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Video Selected',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.blueGrey[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _selectedVideo!.path.split('/').last,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blueGrey[500],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 8,
                top: 8,
                child: IconButton(
                  onPressed: () {
                    setState(() => _selectedVideo = null);
                  },
                  icon: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }

  Future<void> _searchLocation(String query) async {
    if (query.isEmpty) {
      setState(() => _locationSuggestions = []);
      return;
    }

    final Uri url = Uri.parse(
      'https://maps.googleapis.com/maps/api/place/textsearch/json?query=${Uri.encodeComponent(query)}&key=$_googleApiKey',
    );

    final http.Response response = await http.get(url);
    if (response.statusCode == 200) {
      final dynamic data = json.decode(response.body);
      if (data['status'] == 'OK') {
        setState(() {
          _locationSuggestions = List<Map<String, dynamic>>.from(
            data['results'],
          );
        });
      } else {
        debugPrint('Places API error: ${data['status']}');
      }
    } else {
      debugPrint('HTTP error: ${response.statusCode}');
    }
  }

  void _selectLocationFromSuggestion(Map<String, dynamic> suggestion) {
    final dynamic lat = suggestion['geometry']['location']['lat'];
    final dynamic lng = suggestion['geometry']['location']['lng'];
    final LatLng position = LatLng(lat, lng);

    setState(() {
      _selectedLocation = position;
      _locationSuggestions.clear();
      _locationController.text = suggestion['formatted_address'];
      _markers = {
        Marker(markerId: const MarkerId('selected'), position: position),
      };
    });

    _mapController?.animateCamera(CameraUpdate.newLatLngZoom(position, 14));
  }

  void _updateMarker() {
    if (_selectedLocation == null) return;
    _markers.clear();
    _markers.add(
      Marker(
        markerId: const MarkerId('selected-location'),
        position: _selectedLocation!,
      ),
    );
  }

  Future<void> _pickVideo() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? video = await picker.pickVideo(
        source: ImageSource.gallery,
        maxDuration: const Duration(minutes: 5),
      );

      if (video != null) {
        final File file = File(video.path);
        final int fileSize = await file.length();

        if (fileSize > _maxVideoSize) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Video size must be less than 10MB'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }
        setState(() {
          _selectedVideo = file;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error picking video: $e')));
      }
    }
  }

  Future<void> _pickImages() async {
    try {
      final ImagePicker picker = ImagePicker();
      final List<XFile> images = await picker.pickMultiImage();

      if (images.isNotEmpty) {
        for (XFile image in images) {
          final File file = File(image.path);
          final int fileSize = await file.length();

          if (fileSize > _maxImageSize) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Each image must be less than 2MB'),
                  backgroundColor: Colors.red,
                ),
              );
            }
            continue;
          }
          setState(() {
            _selectedImages.add(file);
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error picking images: $e')));
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _submitFarm() async {
    log('Starting _submitFarm function...');

    if (!_validateForm()) {
      log('Form validation failed');
      return;
    }
    log('Form validation passed');

    setState(() => _isLoading = true);

    try {
      final AuthProvider authProvider = Provider.of<AuthProvider>(
        context,
        listen: false,
      );
      final FarmProvider farmProvider = Provider.of<FarmProvider>(
        context,
        listen: false,
      );
      final String? token = authProvider.token;

      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Calculate discounted prices based on entered percentages
      final double normalDiscountPercent = double.parse(
        _normalDiscountController.text,
      );
      final double holidayDiscountPercent = double.parse(
        _holidayDiscountController.text,
      );
      final double normalOriginalPrice = double.parse(
        _normalPriceController.text,
      );
      final double holidayOriginalPrice = double.parse(
        _holidayPriceController.text,
      );
      final double normalDiscountedPrice =
          normalOriginalPrice * (1 - normalDiscountPercent / 100);
      final holidayDiscountedPrice =
          holidayOriginalPrice * (1 - holidayDiscountPercent / 100);

      await farmProvider.addFarm(
        name: _nameController.text,
        description: _descriptionController.text,
        propertyType: _selectedPropertyType,
        area: _areaController.text,
        capacity: _capacityController.text,
        bedrooms: _bedroomsController.text,
        acBedrooms: _acBedroomsController.text,
        normalPrice: normalOriginalPrice.toString(),
        holidayPrice: holidayOriginalPrice.toString(),
        normalDiscountPercent: normalDiscountPercent.toString(),
        holidayDiscountPercent: holidayDiscountPercent.toString(),
        normalDiscountedPrice: normalDiscountedPrice.toString(),
        holidayDiscountedPrice: holidayDiscountedPrice.toString(),
        normalDeposit: _normalDepositController.text,
        holidayDeposit: _holidayDepositController.text,
        checkInTime: _checkInTime,
        checkOutTime: _checkOutTime,
        addressStreet: _streetController.text,
        addressCity: _cityController.text,
        addressState: _stateController.text,
        addressCountry: _countryController.text,
        addressZipCode: _zipCodeController.text,
        locationLatitude: _selectedLocation!.latitude,
        locationLongitude: _selectedLocation!.longitude,
        selectedAmenities: _selectedAmenities,
        houseRules: _houseRules,
        images: _selectedImages,
        video: _selectedVideo,
        token: token,
        context: context,
        ownerName: _ownerNameController.text,
        ownerEmail: _emailController.text,
        ownerPhone: _phoneController.text,
      );

      if (mounted) {
        // Show success dialog
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green[400]),
                  const SizedBox(width: 8),
                  const Text('Success'),
                ],
              ),
              content: const Text('Farm has been added successfully!'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog
                    Navigator.of(context).pushReplacementNamed('/');
                  },
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      }
    } catch (e) {
      log('Error in _submitFarm: $e');
      if (mounted) {
        // Show error dialog
        await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red[400]),
                  const SizedBox(width: 8),
                  const Text('Error'),
                ],
              ),
              content: SingleChildScrollView(
                child: ListBody(
                  children: [
                    const Text('Failed to add farm:'),
                    const SizedBox(height: 8),
                    Text(
                      e.toString(),
                      style: TextStyle(color: Colors.red[700]),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoading = true);

    try {
      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        // Request permission if denied
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        // Handle when permission is denied
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Location permission is required to get current location',
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      // Check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please enable location services'),
              backgroundColor: Colors.red,
            ),
          );
        }
        setState(() => _isLoading = false);
        return;
      }

      // Get current position if permission granted and service enabled
      final Position position = await Geolocator.getCurrentPosition();
      setState(() {
        _selectedLocation = LatLng(position.latitude, position.longitude);
        _locationController.text =
            '${position.latitude}, ${position.longitude}';
        _updateMarker(); // Update marker on the map
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error getting location: $e')));
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _getCurrentLocationForMap() async {
    try {
      // Check location permission
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        // Request permission if denied
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        // If permission denied, use default location
        setState(() {
          _selectedLocation = _defaultLatLng;
        });
        return;
      }

      // Check if location service is enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        // If service disabled, use default location
        setState(() {
          _selectedLocation = _defaultLatLng;
        });
        return;
      }

      // Get current position if permission granted and service enabled
      final Position position = await Geolocator.getCurrentPosition();
      setState(() {
        _selectedLocation = LatLng(position.latitude, position.longitude);
        _locationController.text =
            '${position.latitude}, ${position.longitude}';
        _updateMarker();
      });
    } catch (e) {
      // If any error occurs, use default location
      setState(() {
        _selectedLocation = _defaultLatLng;
      });
    }
  }
}
