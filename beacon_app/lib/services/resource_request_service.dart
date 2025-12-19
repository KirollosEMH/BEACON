import 'dart:async';
import '../database/models/resource_request.dart';

/// Service for managing resource requests with real-time updates
/// This demonstrates how to integrate with a backend API
class ResourceRequestService {
  // Singleton pattern
  static final ResourceRequestService _instance = ResourceRequestService._internal();
  factory ResourceRequestService() => _instance;
  ResourceRequestService._internal();

  // Stream controller for real-time updates
  final _requestsController = StreamController<List<ResourceRequest>>.broadcast();
  
  // Current user's requests
  List<ResourceRequest> _userRequests = [];
  
  // Timer for polling
  Timer? _pollTimer;

  /// Get stream of user requests
  Stream<List<ResourceRequest>> get requestsStream => _requestsController.stream;

  /// Get current requests
  List<ResourceRequest> get currentRequests => List.unmodifiable(_userRequests);

  /// Start polling for updates (call this when app starts or user logs in)
  void startPolling({Duration interval = const Duration(seconds: 5)}) {
    stopPolling(); // Stop any existing timer
    
    // Initial fetch
    fetchRequests();
    
    // Start periodic polling
    _pollTimer = Timer.periodic(interval, (_) => fetchRequests());
  }

  /// Stop polling (call this when user logs out or page is disposed)
  void stopPolling() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  /// Fetch requests from backend API
  Future<void> fetchRequests() async {
    try {
      // TODO: Replace with actual API call
      // Example:
      // final response = await http.get(Uri.parse('$baseUrl/api/requests'));
      // if (response.statusCode == 200) {
      //   final data = jsonDecode(response.body);
      //   _userRequests = (data['requests'] as List)
      //       .map((json) => ResourceRequest.fromJson(json))
      //       .toList();
      //   _requestsController.add(_userRequests);
      // }
      
      // For now, using demo simulation
      print('Fetching requests from backend...');
      
    } catch (e) {
      print('Error fetching requests: $e');
    }
  }

  /// Submit a new request
  Future<bool> submitRequest({
    required ResourceType type,
    required String itemName,
    String? quantity,
    String? description,
    bool isOffer = false,
  }) async {
    try {
      // TODO: Replace with actual API call
      // Example:
      // final response = await http.post(
      //   Uri.parse('$baseUrl/api/requests'),
      //   headers: {'Content-Type': 'application/json'},
      //   body: jsonEncode({
      //     'type': type.toString(),
      //     'itemName': itemName,
      //     'quantity': quantity,
      //     'description': description,
      //     'isOffer': isOffer,
      //   }),
      // );
      // 
      // if (response.statusCode == 201) {
      //   await fetchRequests(); // Refresh list
      //   return true;
      // }
      
      print('Submitting request to backend...');
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Simulate adding to list
      final newRequest = ResourceRequest(
        id: 'req_${DateTime.now().millisecondsSinceEpoch}',
        userId: 'user123',
        type: type,
        itemName: itemName,
        quantity: quantity,
        description: description,
        status: RequestStatus.pending,
        requestedAt: DateTime.now(),
        isOffer: isOffer,
      );
      
      _userRequests.insert(0, newRequest);
      _requestsController.add(_userRequests);
      
      return true;
    } catch (e) {
      print('Error submitting request: $e');
      return false;
    }
  }

  /// Update request status (for coordinators/providers)
  Future<bool> updateRequestStatus({
    required String requestId,
    required RequestStatus newStatus,
    String? notes,
  }) async {
    try {
      // TODO: Replace with actual API call
      // Example:
      // final response = await http.patch(
      //   Uri.parse('$baseUrl/api/requests/$requestId'),
      //   headers: {'Content-Type': 'application/json'},
      //   body: jsonEncode({
      //     'status': newStatus.toString(),
      //     'notes': notes,
      //   }),
      // );
      // 
      // if (response.statusCode == 200) {
      //   await fetchRequests(); // Refresh list
      //   return true;
      // }
      
      print('Updating request status...');
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Simulate update
      final index = _userRequests.indexWhere((r) => r.id == requestId);
      if (index != -1) {
        _userRequests[index] = _userRequests[index].copyWith(
          status: newStatus,
          updatedAt: DateTime.now(),
          notes: notes,
        );
        _requestsController.add(_userRequests);
        return true;
      }
      
      return false;
    } catch (e) {
      print('Error updating request: $e');
      return false;
    }
  }

  /// Delete/cancel a request
  Future<bool> deleteRequest(String requestId) async {
    try {
      // TODO: Replace with actual API call
      // Example:
      // final response = await http.delete(
      //   Uri.parse('$baseUrl/api/requests/$requestId'),
      // );
      // 
      // if (response.statusCode == 200) {
      //   await fetchRequests(); // Refresh list
      //   return true;
      // }
      
      print('Deleting request...');
      await Future.delayed(const Duration(milliseconds: 500));
      
      _userRequests.removeWhere((r) => r.id == requestId);
      _requestsController.add(_userRequests);
      
      return true;
    } catch (e) {
      print('Error deleting request: $e');
      return false;
    }
  }

  /// Dispose service (call when app is closing)
  void dispose() {
    stopPolling();
    _requestsController.close();
  }
}

// Example usage in resources.dart:
//
// class _ResourcesScreenState extends State<ResourcesScreen> {
//   final _service = ResourceRequestService();
//   StreamSubscription? _subscription;
//   
//   @override
//   void initState() {
//     super.initState();
//     
//     // Start polling
//     _service.startPolling();
//     
//     // Listen to stream
//     _subscription = _service.requestsStream.listen((requests) {
//       setState(() {
//         _userRequests = requests;
//       });
//     });
//   }
//   
//   @override
//   void dispose() {
//     _subscription?.cancel();
//     _service.stopPolling();
//     super.dispose();
//   }
//   
//   // When submitting a request:
//   void _submitRequest() async {
//     final success = await _service.submitRequest(
//       type: ResourceType.food,
//       itemName: 'Water',
//       quantity: '10',
//     );
//     
//     if (success) {
//       // Show success message
//     }
//   }
// }
