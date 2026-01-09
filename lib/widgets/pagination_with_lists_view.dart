import 'package:flutter/material.dart';

typedef PaginationItemBuilder<T> = Widget Function(T t);

class PaginationWithListsView<T> extends StatefulWidget {
  final int itemCount;
  final PaginationItemBuilder<T> itemView;
  final Function? separatorView;
  final List<T> dataList;
  final List<Widget> widgets;
  final bool finishPagination;
  final Function? loadingView;
  final EdgeInsetsGeometry? padding;
  final Function? onPaginate;
  final bool separated;
  final int pageLimit;
  final ScrollController? scrollController;
  final ScrollPhysics? physics;
  final bool primary;

  const PaginationWithListsView({
    super.key,
    required this.itemCount,
    required this.itemView,
    required this.dataList,
    required this.widgets,
    this.loadingView,
    this.finishPagination = false,
    this.padding,
    this.onPaginate,
    this.scrollController,
    this.physics,
    this.primary = false,
    required this.pageLimit,
  }) : separated = false,
       separatorView = null;

  const PaginationWithListsView.separated({
    super.key,
    required this.itemCount,
    required this.itemView,
    required this.widgets,
    required this.separatorView,
    required this.dataList,
    this.loadingView,
    this.finishPagination = false,
    this.padding,
    this.onPaginate,
    this.scrollController,
    this.physics,
    this.primary = false,
    required this.pageLimit,
  }) : separated = true;

  @override
  State<PaginationWithListsView<T>> createState() => _PaginationListviewState<T>();
}

class _PaginationListviewState<T> extends State<PaginationWithListsView<T>> {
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
    scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant PaginationWithListsView<T> oldWidget) {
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
    return ListView(
      shrinkWrap: true,
      controller: scrollController,
      children: [...widget.widgets, paginationList()],
    );
  }

  Widget paginationList() {
    if (widget.separated) {
      return ListView.separated(
        primary: widget.primary,
        shrinkWrap: true,
        physics: widget.physics ?? const BouncingScrollPhysics(),
        padding: widget.padding,
        itemBuilder: (BuildContext context, int index) {
          if (widget.itemCount != index) {
            return widget.itemView(widget.dataList[index]);
          } else if (!widget.finishPagination) {
            if (widget.loadingView != null) {
              return widget.loadingView!();
            } else {
              return const _DefaultLoadingView();
            }
          } else {
            return const SizedBox();
          }
        },
        itemCount: finished ? widget.itemCount : (widget.itemCount + 1),
        separatorBuilder: (BuildContext context, int index) {
          return widget.separatorView!();
        },
      );
    } else {
      return ListView.builder(
        physics: const BouncingScrollPhysics(),
        padding: widget.padding,
        itemBuilder: (BuildContext context, int index) {
          if (widget.itemCount != index) {
            return widget.itemView(widget.dataList[index]);
          } else if (!widget.finishPagination) {
            if (widget.loadingView != null) {
              return widget.loadingView!();
            } else {
              return const _DefaultLoadingView();
            }
          } else {
            return const SizedBox();
          }
        },
        itemCount: finished ? widget.itemCount : widget.itemCount + 1,
      );
    }
  }

  void scrollListener() {
    if (scrollController.offset > scrollController.position.maxScrollExtent - 50 &&
        !widget.finishPagination &&
        !paginating) {
      if (widget.onPaginate != null) {
        widget.onPaginate!();
        paginating = true;
      }
    }
  }
}

class _DefaultLoadingView extends StatelessWidget {
  const _DefaultLoadingView();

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
