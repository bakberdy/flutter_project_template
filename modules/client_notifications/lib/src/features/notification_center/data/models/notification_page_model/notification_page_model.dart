import 'package:client_notifications/src/features/notification_center/data/models/notification_model/notification_model.dart';
import 'package:client_notifications/src/features/notification_center/domain/entities/notification_list.dart';
import 'package:json_annotation/json_annotation.dart';

part 'notification_page_model.g.dart';

/// One page of the list as a data source reports it, newest first; the
/// cursor of the next page is null on the last page.
@JsonSerializable()
class NotificationPageModel extends NotificationList {
  const NotificationPageModel({
    required List<NotificationModel> super.items,
    super.nextCursor,
  });

  factory NotificationPageModel.fromJson(Map<String, dynamic> json) =>
      _$NotificationPageModelFromJson(json);

  @override
  List<NotificationModel> get items => super.items.cast<NotificationModel>();

  Map<String, dynamic> toJson() => _$NotificationPageModelToJson(this);
}
