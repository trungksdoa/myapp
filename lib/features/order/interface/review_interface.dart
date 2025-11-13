// lib/features/order/interface/review_interface.dart

import 'package:myapp/features/order/model/review.dart';

abstract class IReviewService {
  Future<ReviewResponse> submitReview(ReviewRequest request);
}
