/// Hierarchical Capabilities - Multi-level permission system
/// Demonstrates admin → moderator → user capability hierarchy
module capability_patterns::hierarchical_caps {
    use sui::object::{Self, UID};
    use sui::tx_context::{Self, TxContext};
    use sui::transfer;

    /// Admin capability - highest level
    public struct AdminCap has key, store {
        id: UID,
    }

    /// Moderator capability - mid level
    public struct ModeratorCap has key, store {
        id: UID,
        granted_by: address, // Track who granted this capability
    }

    /// User capability - basic level
    public struct UserCap has key, store {
        id: UID,
        granted_by: address,
    }

    /// Protected resource that requires capabilities
    public struct ProtectedResource has key {
        id: UID,
        data: vector<u8>,
        admin_only_data: vector<u8>,
    }

    /// Initialize - create admin capability for deployer
    fun init(ctx: &mut TxContext) {
        let admin_cap = AdminCap {
            id: object::new(ctx),
        };
        transfer::transfer(admin_cap, tx_context::sender(ctx));
    }

    /// Admin can create moderator capabilities
    public fun grant_moderator(
        _admin: &AdminCap,
        recipient: address,
        ctx: &mut TxContext
    ) {
        let mod_cap = ModeratorCap {
            id: object::new(ctx),
            granted_by: tx_context::sender(ctx),
        };
        transfer::transfer(mod_cap, recipient);
    }

    /// Moderator can create user capabilities
    public fun grant_user(
        _moderator: &ModeratorCap,
        recipient: address,
        ctx: &mut TxContext
    ) {
        let user_cap = UserCap {
            id: object::new(ctx),
            granted_by: tx_context::sender(ctx),
        };
        transfer::transfer(user_cap, recipient);
    }

    /// Admin can also directly grant user capabilities
    public fun admin_grant_user(
        _admin: &AdminCap,
        recipient: address,
        ctx: &mut TxContext
    ) {
        let user_cap = UserCap {
            id: object::new(ctx),
            granted_by: tx_context::sender(ctx),
        };
        transfer::transfer(user_cap, recipient);
    }

    /// Create a protected resource (admin only)
    public fun create_resource(
        _admin: &AdminCap,
        data: vector<u8>,
        admin_data: vector<u8>,
        ctx: &mut TxContext
    ): ProtectedResource {
        ProtectedResource {
            id: object::new(ctx),
            data,
            admin_only_data: admin_data,
        }
    }

    /// User can read public data
    public fun read_data(_user: &UserCap, resource: &ProtectedResource): &vector<u8> {
        &resource.data
    }

    /// Moderator can modify public data
    public fun modify_data(
        _moderator: &ModeratorCap,
        resource: &mut ProtectedResource,
        new_data: vector<u8>
    ) {
        resource.data = new_data;
    }

    /// Admin can modify admin-only data
    public fun modify_admin_data(
        _admin: &AdminCap,
        resource: &mut ProtectedResource,
        new_data: vector<u8>
    ) {
        resource.admin_only_data = new_data;
    }

    /// Admin can read admin-only data
    public fun read_admin_data(_admin: &AdminCap, resource: &ProtectedResource): &vector<u8> {
        &resource.admin_only_data
    }

    /// Revoke moderator capability (admin only)
    public fun revoke_moderator(_admin: &AdminCap, cap: ModeratorCap) {
        let ModeratorCap { id, granted_by: _ } = cap;
        object::delete(id);
    }

    /// Revoke user capability (moderator or admin)
    public fun revoke_user(_moderator: &ModeratorCap, cap: UserCap) {
        let UserCap { id, granted_by: _ } = cap;
        object::delete(id);
    }

    /// Admin can also revoke user capabilities
    public fun admin_revoke_user(_admin: &AdminCap, cap: UserCap) {
        let UserCap { id, granted_by: _ } = cap;
        object::delete(id);
    }

    /// Transfer resource (admin only)
    public fun transfer_resource(
        _admin: &AdminCap,
        resource: ProtectedResource,
        recipient: address
    ) {
        transfer::transfer(resource, recipient);
    }

    /// Destroy resource (admin only)
    public fun destroy_resource(_admin: &AdminCap, resource: ProtectedResource) {
        let ProtectedResource { id, data: _, admin_only_data: _ } = resource;
        object::delete(id);
    }

    #[test_only]
    public fun init_for_testing(ctx: &mut TxContext) {
        init(ctx);
    }
}
