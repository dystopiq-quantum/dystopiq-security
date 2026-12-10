// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {StdInvariant} from "forge-std/StdInvariant.sol";
import {DystopiqAccount} from "../contracts/src/account/DystopiqAccount.sol";
import {DystopiqAccountFactory} from "../contracts/src/account/DystopiqAccountFactory.sol";
import {SchemeRegistry} from "../contracts/src/registry/SchemeRegistry.sol";
import {IPQVerifier} from "../contracts/src/interfaces/IPQVerifier.sol";

/// @notice Fast deterministic mock verifier for stateful invariant fuzzing.
///         Full cryptographic ML-DSA-44 verification is tested in dystopiq-quantum/mldsa-evm
///         and dystopiq-quantum/dystopiq.
contract FastMockPQVerifier is IPQVerifier {
    uint16 public constant override algId = 0x0101;
    uint256 public constant override publicKeyLength = 32;
    uint256 public constant override signatureLength = 32;

    function verify(bytes calldata publicKey, bytes calldata message, bytes calldata signature)
        external
        pure
        override
        returns (bool)
    {
        if (publicKey.length != 32 || signature.length != 32) return false;
        return bytes32(signature) == keccak256(abi.encodePacked(publicKey, message));
    }
}

contract MockTarget {
    uint256 public calls;
    uint256 public totalReceived;

    function ping(uint256 x) external payable returns (uint256) {
        calls += 1;
        totalReceived += msg.value;
        return x;
    }

    function other(uint256 x) external payable returns (uint256) {
        calls += 1;
        totalReceived += msg.value;
        return x + 1;
    }
}

contract AccountHandler is Test {
    DystopiqAccount public acct;
    MockTarget public target;
    FastMockPQVerifier public verifier;

    uint256 public ownerKey = 0xA11CE;
    address public owner;
    bytes public pqPk;

    uint256 public sessionKey = 0x5E55101;
    address public sessionAddr;

    address public guardian = address(0x60A2D1A1);
    address public attacker = address(0xBAD0001);
    address public recipient = address(0xB0B0001);

    // Ghost variables tracking expected invariants
    uint256 public ghostLastNonce;
    uint256 public ghostHybridSettingChanges;
    uint256 public ghostClassicAttempts;
    uint256 public ghostClassicSucceeded;
    uint256 public ghostClassicSpentInWindow;
    uint64 public ghostWindowStart;
    uint256 public ghostMaxDailyLimitInWindow;
    bool public ghostSettingsCorrupted;
    bool public ghostSessionViolation;
    bool public ghostRecoveryPremature;

    uint256 public ghostSessionInitialBudget;
    uint256 public ghostSessionSpent;
    uint64 public ghostSessionLastNonce;
    uint64 public ghostSessionExpiry;
    uint128 public ghostSessionMaxPerCall;

    uint64 public ghostRecoveryStartedAt;

    constructor(DystopiqAccount acct_, MockTarget target_, FastMockPQVerifier verifier_, bytes memory pqPk_) {
        acct = acct_;
        target = target_;
        verifier = verifier_;
        owner = vm.addr(ownerKey);
        sessionAddr = vm.addr(sessionKey);
        pqPk = pqPk_;
        ghostWindowStart = acct.dayStart();
        ghostMaxDailyLimitInWindow = acct.dailyLimit();
    }

    function _ecSign(uint256 key, bytes32 digest) internal pure returns (bytes memory) {
        (uint8 v, bytes32 r, bytes32 s) = vm.sign(key, digest);
        return abi.encodePacked(r, s, v);
    }

    function _pqSign(bytes memory pk, bytes32 digest) internal pure returns (bytes memory) {
        return abi.encodePacked(keccak256(abi.encodePacked(pk, abi.encodePacked(digest))));
    }

    function _noFee() internal pure returns (DystopiqAccount.Fee memory f) {}

    function _execHybrid(DystopiqAccount.Call memory c) internal returns (bool) {
        uint256 deadline = block.timestamp + 1 hours;
        bytes32 d = acct.executeDigest(c, deadline, _noFee(), acct.nonce());
        try acct.executeHybrid(c, deadline, _noFee(), _ecSign(ownerKey, d), pqPk, _pqSign(pqPk, d)) {
            return true;
        } catch {
            return false;
        }
    }

    // --------------------------------------------------------- fuzz actions

    function action_warp(uint32 dt) external {
        uint256 step = bound(uint256(dt), 1, 2 days);
        vm.warp(block.timestamp + step);
    }

    function action_classicTransfer(uint96 rawVal) external {
        uint256 val = bound(uint256(rawVal), 0, 2 ether);
        uint256 deadline = block.timestamp + 1 hours;
        uint256 n = acct.nonce();
        bytes32 d = acct.classicDigest(recipient, val, deadline, n);
        bytes memory sig = _ecSign(ownerKey, d);

        uint256 limitBefore = acct.dailyLimit();
        uint64 dayStartBefore = acct.dayStart();
        uint256 spentBefore = acct.spentToday();
        bool rolls = block.timestamp >= uint256(dayStartBefore) + 1 days;
        uint256 avail = rolls ? limitBefore : (limitBefore > spentBefore ? limitBefore - spentBefore : 0);

        ghostClassicAttempts += 1;
        try acct.executeClassic(payable(recipient), val, deadline, sig) {
            ghostClassicSucceeded += 1;
            if (val > avail) {
                ghostSettingsCorrupted = true;
            }
            if (rolls) {
                ghostWindowStart = acct.dayStart();
                ghostClassicSpentInWindow = val;
                ghostMaxDailyLimitInWindow = limitBefore;
            } else {
                ghostClassicSpentInWindow += val;
                if (limitBefore > ghostMaxDailyLimitInWindow) {
                    ghostMaxDailyLimitInWindow = limitBefore;
                }
            }
        } catch {
            // Reverts are expected when over daily limit
        }
    }

    function action_classicSelfCallAttempt() external {
        uint256 deadline = block.timestamp + 1 hours;
        bytes32 d = acct.classicDigest(address(acct), 0, deadline, acct.nonce());
        try acct.executeClassic(payable(address(acct)), 0, deadline, _ecSign(ownerKey, d)) {
            ghostSettingsCorrupted = true;
        } catch {}
    }

    function action_directSettingsAttack(uint256 newLimit, address newOwner) external {
        vm.startPrank(attacker);
        try acct.setDailyLimit(newLimit) {
            ghostSettingsCorrupted = true;
        } catch {}
        try acct.setOwner(newOwner == address(0) ? attacker : newOwner) {
            ghostSettingsCorrupted = true;
        } catch {}
        try acct.setGuardian(attacker) {
            ghostSettingsCorrupted = true;
        } catch {}
        try acct.authorizeSession(attacker, address(target), MockTarget.ping.selector, uint64(block.timestamp + 1 days), 1 ether, 1 ether) {
            ghostSettingsCorrupted = true;
        } catch {}
        vm.stopPrank();
    }

    function action_hybridSetDailyLimit(uint96 rawLimit) external {
        uint256 newLimit = bound(uint256(rawLimit), 0, 5 ether);
        DystopiqAccount.Call memory c = DystopiqAccount.Call(
            address(acct),
            0,
            abi.encodeCall(DystopiqAccount.setDailyLimit, (newLimit))
        );
        if (_execHybrid(c)) {
            ghostHybridSettingChanges += 1;
            if (newLimit > ghostMaxDailyLimitInWindow) ghostMaxDailyLimitInWindow = newLimit;
        }
    }

    function action_hybridAuthorizeSession(uint32 ttl, uint64 rawMaxPerCall, uint64 rawBudget) external {
        uint64 expiry = uint64(block.timestamp) + uint64(bound(uint256(ttl), 60, 1 days));
        uint128 maxPerCall = uint128(bound(uint256(rawMaxPerCall), 0, 0.5 ether));
        uint128 budget = uint128(bound(uint256(rawBudget), maxPerCall, 2 ether));

        DystopiqAccount.Call memory c = DystopiqAccount.Call(
            address(acct),
            0,
            abi.encodeCall(
                DystopiqAccount.authorizeSession,
                (sessionAddr, address(target), MockTarget.ping.selector, expiry, maxPerCall, budget)
            )
        );
        if (_execHybrid(c)) {
            ghostHybridSettingChanges += 1;
            ghostSessionInitialBudget = budget;
            ghostSessionSpent = 0;
            ghostSessionLastNonce = 0;
            ghostSessionExpiry = expiry;
            ghostSessionMaxPerCall = maxPerCall;
        }
    }

    function action_sessionCall(uint64 rawVal, bool wrongSelector, bool wrongTarget) external {
        DystopiqAccount.Session memory s = acct.sessionOf(sessionAddr);
        uint256 val = bound(uint256(rawVal), 0, 1 ether);
        address t = wrongTarget ? address(acct) : address(target);
        bytes memory data = wrongSelector
            ? abi.encodeCall(MockTarget.other, (7))
            : abi.encodeCall(MockTarget.ping, (7));
        DystopiqAccount.Call memory c = DystopiqAccount.Call(t, val, data);
        uint256 deadline = block.timestamp + 1 hours;
        bytes32 d = acct.sessionDigest(sessionAddr, c, s.nonce, deadline);
        bytes memory sig = _ecSign(sessionKey, d);

        bool shouldFail = !s.active || block.timestamp >= s.expiry || wrongTarget || wrongSelector
            || val > s.maxValuePerCall || val > s.valueBudget;

        try acct.executeSession(sessionAddr, c, deadline, sig) {
            if (shouldFail) {
                ghostSessionViolation = true;
            }
            ghostSessionSpent += val;
            ghostSessionLastNonce = s.nonce + 1;
        } catch {
            // Expected on out-of-scope or expired session calls
        }
    }

    function action_startRecovery(bool asAttacker) external {
        address caller = asAttacker ? attacker : guardian;
        vm.prank(caller);
        try acct.startRecovery(address(0x9999), 0x0101, keccak256("recovered-pq")) {
            if (asAttacker) {
                ghostSettingsCorrupted = true;
            }
            ghostRecoveryStartedAt = uint64(block.timestamp);
        } catch {}
    }

    function action_tryCompleteRecovery() external {
        (,,, uint64 eta) = acct.pendingRecovery();
        try acct.completeRecovery() {
            if (eta == 0 || block.timestamp < eta || eta < ghostRecoveryStartedAt + acct.RECOVERY_DELAY()) {
                ghostRecoveryPremature = true;
            }
            // Restore owner/pq via recovery would change keys; keep test state consistent by cancelling instead in most paths
        } catch {}
    }

    function action_cancelRecovery() external {
        DystopiqAccount.Call memory c = DystopiqAccount.Call(
            address(acct),
            0,
            abi.encodeCall(DystopiqAccount.cancelRecovery, ())
        );
        _execHybrid(c);
    }

    function recordNonce() external {
        uint256 cur = acct.nonce();
        if (cur < ghostLastNonce) {
            ghostSettingsCorrupted = true;
        }
        ghostLastNonce = cur;
    }
}

contract DystopiqAccountInvariantTest is StdInvariant, Test {
    FastMockPQVerifier internal verifier;
    SchemeRegistry internal registry;
    DystopiqAccountFactory internal factory;
    DystopiqAccount internal acct;
    MockTarget internal target;
    AccountHandler internal handler;

    uint256 internal prevNonce;

    function setUp() public {
        verifier = new FastMockPQVerifier();
        uint16[] memory ids = new uint16[](1);
        ids[0] = 0x0101;
        address[] memory vs = new address[](1);
        vs[0] = address(verifier);
        registry = new SchemeRegistry(address(this), 2 days, ids, vs);
        factory = new DystopiqAccountFactory(registry);

        bytes memory pqPk = abi.encodePacked(keccak256("invariant-pq-key"));
        address owner = vm.addr(0xA11CE);
        acct = factory.createAccount(owner, 0x0101, pqPk, 1 ether, address(0x60A2D1A1), bytes32(0));
        vm.deal(address(acct), 1000 ether);

        target = new MockTarget();
        handler = new AccountHandler(acct, target, verifier, pqPk);
        targetContract(address(handler));
    }

    function invariant_nonceMonotonic() public {
        uint256 cur = acct.nonce();
        assertGe(cur, prevNonce, "nonce decreased");
        prevNonce = cur;
    }

    function invariant_settingsOnlyViaHybrid() public view {
        assertFalse(handler.ghostSettingsCorrupted(), "settings modified outside hybrid/recovery path");
        assertTrue(acct.initialized(), "initialized flag cleared");
    }

    function invariant_classicBoundedByDailyLimit() public view {
        uint256 boundLimit = acct.dailyLimit() > handler.ghostMaxDailyLimitInWindow()
            ? acct.dailyLimit()
            : handler.ghostMaxDailyLimitInWindow();
        assertLe(handler.ghostClassicSpentInWindow(), boundLimit, "classic spend exceeded daily limit");
    }

    function invariant_sessionsScopedAndExpiring() public view {
        assertFalse(handler.ghostSessionViolation(), "session executed out of scope or after expiry");
        assertLe(handler.ghostSessionSpent(), handler.ghostSessionInitialBudget(), "session spend exceeded budget");
        DystopiqAccount.Session memory s = acct.sessionOf(handler.sessionAddr());
        if (s.active) {
            assertEq(s.target, address(target), "session target drifted");
            assertTrue(s.target != address(acct), "session targets self");
            assertEq(s.nonce, handler.ghostSessionLastNonce(), "session nonce drifted");
        }
    }

    function invariant_recoveryDelayEnforced() public view {
        assertFalse(handler.ghostRecoveryPremature(), "recovery completed before RECOVERY_DELAY");
        (,,, uint64 eta) = acct.pendingRecovery();
        if (eta != 0) {
            assertGe(eta, handler.ghostRecoveryStartedAt() + acct.RECOVERY_DELAY(), "recovery eta below delay");
        }
    }
}
