import 'package:aavak_egs/api/api_error.dart';
import 'package:aavak_egs/api/api_res.dart';
import 'package:aavak_egs/api/enums.dart';
import 'package:aavak_egs/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ApiFuture<T> extends StatelessWidget {
  final Rx<ApiRes<T>> rxValue;
  final Function widget;
  final VoidCallback? onRetryTap;
  final Function? loadingView;
  final Function? errorView;
  final Function? emptyView;
  final Function? noneView;

  const ApiFuture({
    super.key,
    required this.rxValue,
    required this.widget,
    this.onRetryTap,
    this.loadingView,
    this.errorView,
    this.emptyView,
    this.noneView,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      switch (rxValue.value.status) {
        case ApiStatus.loading:
          if (loadingView != null) {
            return loadingView!();
          } else {
            return const _DefaultLoadingView();
          }
        case ApiStatus.success:
          return widget();
        case ApiStatus.empty:
          if (emptyView != null) {
            return emptyView!();
          } else {
            return const _DefaultEmptyView();
          }
        case ApiStatus.error:
          if (errorView != null) {
            return errorView!();
          } else {
            return DefaultErrorView(
              error: rxValue.value.error,
              onRetryTap: onRetryTap,
              retry: onRetryTap != null,
            );
          }
        default:
          return noneView == null ? const SizedBox() : noneView!();
      }
    });
  }
}

class _DefaultLoadingView extends StatelessWidget {
  const _DefaultLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(
        color: AppColors.favoriteBlue,
      ),
    );
  }
}

class _DefaultEmptyView extends StatelessWidget {
  const _DefaultEmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        "No data",
        style: TextStyle(
          color: Colors.black54,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class DefaultErrorView extends StatelessWidget {
  final ApiError error;
  final bool retry;
  final VoidCallback? onRetryTap;

  const DefaultErrorView({
    super.key,
    required this.error,
    this.retry = false,
    this.onRetryTap,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 80,
              color: AppColors.dangerPink,
            ),
            const SizedBox(height: 16),
            Text(
              error.title,
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.black54,
                fontWeight: FontWeight.w400,
                fontSize: 14,
              ),
            ),
            if (retry) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onRetryTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.favoriteBlue,
                  minimumSize: const Size(120, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  "Retry",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            ],
          ],
        ),
      ),
    );
  }
}
