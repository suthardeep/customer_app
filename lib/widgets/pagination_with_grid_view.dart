import 'package:flutter/material.dart';

typedef PaginationGridItemBuilder<T> = Widget Function(T t);

class PaginationWithGridView<T> extends StatefulWidget {
  final int itemCount;
  final PaginationGridItemBuilder<T> itemView;
  final List<T> dataList;
  final List<Widget> headerWidgets;
  final bool finishPagination;
  final Function? loadingView;
  final EdgeInsetsGeometry? padding;
  final Function? onPaginate;
  final int pageLimit;
  final ScrollController? scrollController;
  final ScrollPhysics? physics;
  final SliverGridDelegate gridDelegate;
  final MainAxisAlignment mainAxisAlignment;
  final CrossAxisAlignment crossAxisAlignment;

  const PaginationWithGridView({
    super.key,
    required this.itemCount,
    required this.itemView,
    required this.dataList,
    required this.headerWidgets,
    required this.gridDelegate,
    this.loadingView,
    this.finishPagination = false,
    this.padding,
    this.onPaginate,
    this.scrollController,
    this.physics,
    required this.pageLimit,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.start,
  });

  @override
  State<PaginationWithGridView<T>> createState() => _PaginationGridViewState<T>();
}

class _PaginationGridViewState<T> extends State<PaginationWithGridView<T>> {
  late ScrollController scrollController;
  bool paginating = false;
  bool finished = false;

  @override
  void initState() {
    scrollController = widget.scrollController ?? ScrollController();
    finished = widget.itemCount == 0 || widget.itemCount < widget.pageLimit;
    scrollController.addListener(scrollListener);
    super.initState();
  }

  @override
  void dispose() {
    scrollController.removeListener(scrollListener);
    if (widget.scrollController == null) {
      scrollController.dispose();
    }
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant PaginationWithGridView<T> oldWidget) {
    if (widget.itemCount > oldWidget.itemCount) {
      setState(() {
        paginating = false;
        finished = widget.itemCount == 0 || widget.itemCount < widget.pageLimit;
      });
    } else {
      setState(() {
        finished = true;
      });
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: scrollController,
      physics: widget.physics ?? const AlwaysScrollableScrollPhysics(),
      child: Column(
        mainAxisAlignment: widget.mainAxisAlignment,
        crossAxisAlignment: widget.crossAxisAlignment,
        children: [...widget.headerWidgets, paginationGrid()],
      ),
    );
  }

  Widget paginationGrid() {
    final itemsToShow = finished ? widget.itemCount : widget.itemCount + 1;
    final isLoading = !finished && paginating;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: widget.padding,
      gridDelegate: widget.gridDelegate,
      itemCount: itemsToShow,
      itemBuilder: (BuildContext context, int index) {
        if (index < widget.itemCount) {
          return widget.itemView(widget.dataList[index]);
        } else if (!widget.finishPagination && isLoading) {
          if (widget.loadingView != null) {
            return widget.loadingView!();
          } else {
            return const _DefaultGridLoadingView();
          }
        } else {
          return const SizedBox();
        }
      },
    );
  }

  void scrollListener() {
    if (scrollController.offset > scrollController.position.maxScrollExtent - 200 &&
        !widget.finishPagination &&
        !paginating) {
      if (widget.onPaginate != null) {
        widget.onPaginate!();
        paginating = true;
      }
    }
  }
}

class _DefaultGridLoadingView extends StatelessWidget {
  const _DefaultGridLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(10),
        child: CircularProgressIndicator.adaptive(),
      ),
    );
  }
}
