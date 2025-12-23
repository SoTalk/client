import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/websocket/websocket_client.dart';
import '../../../../core/websocket/websocket_event.dart';
import '../../domain/usecases/add_member.dart';
import '../../domain/usecases/create_group.dart';
import '../../domain/usecases/get_group_details.dart';
import '../../domain/usecases/leave_group.dart';
import '../../domain/usecases/remove_member.dart';
import '../../domain/usecases/update_group.dart';
import '../../domain/repositories/group_repository.dart';
import 'group_event.dart';
import 'group_state.dart';

@injectable
class GroupBloc extends Bloc<GroupEvent, GroupState> {
  final CreateGroup createGroup;
  final GetGroupDetails getGroupDetails;
  final UpdateGroup updateGroup;
  final AddMember addMember;
  final RemoveMember removeMember;
  final LeaveGroup leaveGroup;
  final GroupRepository repository;
  final WebSocketClient webSocketClient;

  StreamSubscription? _webSocketSubscription;

  GroupBloc({
    required this.createGroup,
    required this.getGroupDetails,
    required this.updateGroup,
    required this.addMember,
    required this.removeMember,
    required this.leaveGroup,
    required this.repository,
    required this.webSocketClient,
  }) : super(const GroupInitial()) {
    on<LoadUserGroups>(_onLoadUserGroups);
    on<CreateGroupEvent>(_onCreateGroup);
    on<LoadGroupDetails>(_onLoadGroupDetails);
    on<UpdateGroupEvent>(_onUpdateGroup);
    on<DeleteGroupEvent>(_onDeleteGroup);
    on<AddMemberEvent>(_onAddMember);
    on<RemoveMemberEvent>(_onRemoveMember);
    on<LeaveGroupEvent>(_onLeaveGroup);
    on<LoadGroupMembers>(_onLoadGroupMembers);
    on<UpdateMemberRoleEvent>(_onUpdateMemberRole);
    on<UpdateGroupSettingsEvent>(_onUpdateGroupSettings);
    on<GroupUpdatedFromWebSocket>(_onGroupUpdatedFromWebSocket);
    on<GroupMemberJoinedFromWebSocket>(_onGroupMemberJoinedFromWebSocket);
    on<GroupMemberLeftFromWebSocket>(_onGroupMemberLeftFromWebSocket);

    // Listen to WebSocket events
    _subscribeToWebSocket();
  }

  Future<void> _onLoadUserGroups(
    LoadUserGroups event,
    Emitter<GroupState> emit,
  ) async {
    emit(const GroupLoading());

    final result = await repository.getUserGroups();
    result.fold(
      (failure) => emit(GroupError(failure.message)),
      (groups) => emit(GroupsLoaded(groups)),
    );
  }

  Future<void> _onCreateGroup(
    CreateGroupEvent event,
    Emitter<GroupState> emit,
  ) async {
    emit(const GroupLoading());

    final result = await createGroup(
      name: event.name,
      description: event.description,
      avatar: event.avatar,
      maxMembers: event.maxMembers,
      settings: event.settings,
    );

    result.fold(
      (failure) => emit(GroupError(failure.message)),
      (group) => emit(GroupCreated(group)),
    );
  }

  Future<void> _onLoadGroupDetails(
    LoadGroupDetails event,
    Emitter<GroupState> emit,
  ) async {
    emit(const GroupLoading());

    final groupResult = await getGroupDetails(event.groupId);
    final membersResult = await repository.getGroupMembers(event.groupId);

    groupResult.fold(
      (failure) => emit(GroupError(failure.message)),
      (group) {
        membersResult.fold(
          (failure) => emit(GroupError(failure.message)),
          (members) => emit(GroupDetailsLoaded(group: group, members: members)),
        );
      },
    );
  }

  Future<void> _onUpdateGroup(
    UpdateGroupEvent event,
    Emitter<GroupState> emit,
  ) async {
    emit(const GroupLoading());

    final result = await updateGroup(
      groupId: event.groupId,
      name: event.name,
      description: event.description,
      avatar: event.avatar,
      maxMembers: event.maxMembers,
    );

    result.fold(
      (failure) => emit(GroupError(failure.message)),
      (group) => emit(GroupUpdated(group)),
    );
  }

  Future<void> _onDeleteGroup(
    DeleteGroupEvent event,
    Emitter<GroupState> emit,
  ) async {
    emit(const GroupLoading());

    final result = await repository.deleteGroup(event.groupId);
    result.fold(
      (failure) => emit(GroupError(failure.message)),
      (_) => emit(const GroupDeleted()),
    );
  }

  Future<void> _onAddMember(
    AddMemberEvent event,
    Emitter<GroupState> emit,
  ) async {
    emit(const GroupLoading());

    final result = await addMember(
      groupId: event.groupId,
      userId: event.userId,
      role: event.role,
    );

    result.fold(
      (failure) => emit(GroupError(failure.message)),
      (_) => emit(const MemberAdded()),
    );
  }

  Future<void> _onRemoveMember(
    RemoveMemberEvent event,
    Emitter<GroupState> emit,
  ) async {
    emit(const GroupLoading());

    final result = await removeMember(
      groupId: event.groupId,
      userId: event.userId,
    );

    result.fold(
      (failure) => emit(GroupError(failure.message)),
      (_) => emit(const MemberRemoved()),
    );
  }

  Future<void> _onLoadGroupMembers(
    LoadGroupMembers event,
    Emitter<GroupState> emit,
  ) async {
    emit(const GroupLoading());

    final result = await repository.getGroupMembers(event.groupId);
    result.fold(
      (failure) => emit(GroupError(failure.message)),
      (members) {
        // Reload full group details with members
        add(LoadGroupDetails(event.groupId));
      },
    );
  }

  Future<void> _onUpdateMemberRole(
    UpdateMemberRoleEvent event,
    Emitter<GroupState> emit,
  ) async {
    emit(const GroupLoading());

    final result = await repository.updateMemberRole(
      groupId: event.groupId,
      userId: event.userId,
      role: event.role,
    );

    result.fold(
      (failure) => emit(GroupError(failure.message)),
      (_) => emit(const MemberRoleUpdated()),
    );
  }

  Future<void> _onUpdateGroupSettings(
    UpdateGroupSettingsEvent event,
    Emitter<GroupState> emit,
  ) async {
    emit(const GroupLoading());

    final result = await repository.updateGroupSettings(
      groupId: event.groupId,
      settings: event.settings,
    );

    result.fold(
      (failure) => emit(GroupError(failure.message)),
      (_) => emit(const GroupSettingsUpdated()),
    );
  }

  Future<void> _onLeaveGroup(
    LeaveGroupEvent event,
    Emitter<GroupState> emit,
  ) async {
    emit(const GroupLoading());

    final result = await leaveGroup(event.groupId);
    result.fold(
      (failure) => emit(GroupError(failure.message)),
      (_) => emit(const GroupLeft()),
    );
  }

  // WebSocket event handlers
  void _subscribeToWebSocket() {
    _webSocketSubscription = webSocketClient.eventStream.listen((event) {
      switch (event.type) {
        case WebSocketEventType.groupUpdated:
        case WebSocketEventType.groupSettingsUpdated:
          final payload = GroupPayload.fromJson(event.payload);
          add(GroupUpdatedFromWebSocket(payload.id));
          break;

        case WebSocketEventType.groupMemberJoined:
          final payload = GroupMemberPayload.fromJson(event.payload);
          add(GroupMemberJoinedFromWebSocket(
            groupId: payload.groupId,
            userId: payload.userId,
            username: payload.username,
          ));
          break;

        case WebSocketEventType.groupMemberLeft:
        case WebSocketEventType.groupMemberRemoved:
        case WebSocketEventType.groupMemberRoleChanged:
          final payload = GroupMemberPayload.fromJson(event.payload);
          add(GroupMemberLeftFromWebSocket(
            groupId: payload.groupId,
            userId: payload.userId,
          ));
          break;

        case WebSocketEventType.groupDeleted:
          // Group was deleted, reload user groups
          add(LoadUserGroups());
          break;
      }
    });
  }

  Future<void> _onGroupUpdatedFromWebSocket(
    GroupUpdatedFromWebSocket event,
    Emitter<GroupState> emit,
  ) async {
    // Reload group details if currently viewing this group
    if (state is GroupDetailsLoaded) {
      final currentState = state as GroupDetailsLoaded;
      if (currentState.group.id == event.groupId) {
        add(LoadGroupDetails(event.groupId));
      }
    }
  }

  Future<void> _onGroupMemberJoinedFromWebSocket(
    GroupMemberJoinedFromWebSocket event,
    Emitter<GroupState> emit,
  ) async {
    // Reload group details if currently viewing this group
    if (state is GroupDetailsLoaded) {
      final currentState = state as GroupDetailsLoaded;
      if (currentState.group.id == event.groupId) {
        add(LoadGroupDetails(event.groupId));
      }
    }
  }

  Future<void> _onGroupMemberLeftFromWebSocket(
    GroupMemberLeftFromWebSocket event,
    Emitter<GroupState> emit,
  ) async {
    // Reload group details if currently viewing this group
    if (state is GroupDetailsLoaded) {
      final currentState = state as GroupDetailsLoaded;
      if (currentState.group.id == event.groupId) {
        add(LoadGroupDetails(event.groupId));
      }
    }
  }

  @override
  Future<void> close() {
    _webSocketSubscription?.cancel();
    return super.close();
  }
}
