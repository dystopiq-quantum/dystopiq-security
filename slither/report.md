**THIS CHECKLIST IS NOT COMPLETE**. Use `--show-ignored-findings` to show all the results.
INFO:Slither:. analyzed (64 contracts with 102 detectors), 82 result(s) found
Summary
 - [arbitrary-send-eth](#arbitrary-send-eth) (2 results) (High)
 - [incorrect-equality](#incorrect-equality) (5 results) (Medium)
 - [unused-return](#unused-return) (1 results) (Medium)
 - [missing-zero-check](#missing-zero-check) (2 results) (Low)
 - [calls-loop](#calls-loop) (4 results) (Low)
 - [reentrancy-events](#reentrancy-events) (1 results) (Low)
 - [timestamp](#timestamp) (15 results) (Low)
 - [assembly](#assembly) (22 results) (Informational)
 - [cyclomatic-complexity](#cyclomatic-complexity) (1 results) (Informational)
 - [low-level-calls](#low-level-calls) (3 results) (Informational)
 - [too-many-digits](#too-many-digits) (17 results) (Informational)
 - [unindexed-event-address](#unindexed-event-address) (2 results) (Informational)
 - [unused-state](#unused-state) (7 results) (Informational)
## arbitrary-send-eth
Impact: High
Confidence: Medium
 - [ ] ID-0
[DystopiqAccount._payFee(DystopiqAccount.Fee)](contracts/src/account/DystopiqAccount.sol#L420-L430) sends eth to arbitrary user
	Dangerous calls:
	- [(ok,None) = address(to).call{value: fee.amount}()](contracts/src/account/DystopiqAccount.sol#L424)

contracts/src/account/DystopiqAccount.sol#L420-L430


 - [ ] ID-1
[DystopiqAccount._call(address,uint256,bytes)](contracts/src/account/DystopiqAccount.sol#L432-L436) sends eth to arbitrary user
	Dangerous calls:
	- [(ok,ret) = target.call{value: value}(data)](contracts/src/account/DystopiqAccount.sol#L433)

contracts/src/account/DystopiqAccount.sol#L432-L436


## incorrect-equality
Impact: Medium
Confidence: High
 - [ ] ID-2
[DystopiqAccount.completeRecovery()](contracts/src/account/DystopiqAccount.sol#L360-L370) uses a dangerous strict equality:
	- [r.eta == 0](contracts/src/account/DystopiqAccount.sol#L362)

contracts/src/account/DystopiqAccount.sol#L360-L370


 - [ ] ID-3
[SchemeRegistry.isActive(uint16)](contracts/src/registry/SchemeRegistry.sol#L78-L80) uses a dangerous strict equality:
	- [_schemes[algId].status == Status.Active](contracts/src/registry/SchemeRegistry.sol#L79)

contracts/src/registry/SchemeRegistry.sol#L78-L80


 - [ ] ID-4
[SchemeRegistry.applyChange(uint16)](contracts/src/registry/SchemeRegistry.sol#L117-L123) uses a dangerous strict equality:
	- [c.eta == 0](contracts/src/registry/SchemeRegistry.sol#L119)

contracts/src/registry/SchemeRegistry.sol#L117-L123


 - [ ] ID-5
[SchemeRegistry._set(uint16,address,SchemeRegistry.Status)](contracts/src/registry/SchemeRegistry.sol#L140-L144) uses a dangerous strict equality:
	- [_schemes[algId].status == Status.None](contracts/src/registry/SchemeRegistry.sol#L141)

contracts/src/registry/SchemeRegistry.sol#L140-L144


 - [ ] ID-6
[SchemeRegistry.isUsable(uint16)](contracts/src/registry/SchemeRegistry.sol#L72-L75) uses a dangerous strict equality:
	- [s == Status.Active || s == Status.Deprecated](contracts/src/registry/SchemeRegistry.sol#L74)

contracts/src/registry/SchemeRegistry.sol#L72-L75


## unused-return
Impact: Medium
Confidence: Medium
 - [ ] ID-7
[DystopiqAccount.isValidSignature(bytes32,bytes)](contracts/src/account/DystopiqAccount.sol#L376-L384) ignores return value by [(rec,err,None) = ECDSA.tryRecover(digest,ecdsaSig)](contracts/src/account/DystopiqAccount.sol#L379)

contracts/src/account/DystopiqAccount.sol#L376-L384


## missing-zero-check
Impact: Low
Confidence: Medium
 - [ ] ID-8
[DystopiqAccount.initialize(address,uint16,bytes32,uint256,address).guardian_](contracts/src/account/DystopiqAccount.sol#L138) lacks a zero-check on :
		- [guardian = guardian_](contracts/src/account/DystopiqAccount.sol#L149)

contracts/src/account/DystopiqAccount.sol#L138


 - [ ] ID-9
[DystopiqAccount.setGuardian(address).guardian_](contracts/src/account/DystopiqAccount.sol#L335) lacks a zero-check on :
		- [guardian = guardian_](contracts/src/account/DystopiqAccount.sol#L336)

contracts/src/account/DystopiqAccount.sol#L335


## calls-loop
Impact: Low
Confidence: Medium
 - [ ] ID-10
[PQMultisig._setConfig(PQMultisig.Signer[],uint256,uint64)](contracts/src/governance/PQMultisig.sol#L150-L164) has external calls inside a loop: [require(bool,string)(registry.isActive(signers_[i].algId),scheme not active)](contracts/src/governance/PQMultisig.sol#L156)
	Calls stack containing the loop:
		PQMultisig.setConfig(PQMultisig.Signer[],uint256,uint64)

contracts/src/governance/PQMultisig.sol#L150-L164


 - [ ] ID-11
[SchemeRegistry._checkVerifier(uint16,address)](contracts/src/registry/SchemeRegistry.sol#L135-L138) has external calls inside a loop: [IPQVerifier(verifier).algId() != algId](contracts/src/registry/SchemeRegistry.sol#L137)
	Calls stack containing the loop:
		SchemeRegistry.constructor(address,uint64,uint16[],address[])

contracts/src/registry/SchemeRegistry.sol#L135-L138


 - [ ] ID-12
[PQMultisig._setConfig(PQMultisig.Signer[],uint256,uint64)](contracts/src/governance/PQMultisig.sol#L150-L164) has external calls inside a loop: [require(bool,string)(registry.isActive(signers_[i].algId),scheme not active)](contracts/src/governance/PQMultisig.sol#L156)
	Calls stack containing the loop:
		PQMultisig.constructor(SchemeRegistry,PQMultisig.Signer[],uint256,uint64)

contracts/src/governance/PQMultisig.sol#L150-L164


 - [ ] ID-13
[DystopiqAccount._call(address,uint256,bytes)](contracts/src/account/DystopiqAccount.sol#L432-L436) has external calls inside a loop: [(ok,ret) = target.call{value: value}(data)](contracts/src/account/DystopiqAccount.sol#L433)
	Calls stack containing the loop:
		DystopiqAccount.executeBatch(DystopiqAccount.Call[])

contracts/src/account/DystopiqAccount.sol#L432-L436


## reentrancy-events
Impact: Low
Confidence: Medium
 - [ ] ID-14
Reentrancy in [DystopiqAccountFactory.createAccount(address,uint16,bytes,uint256,address,bytes32)](contracts/src/account/DystopiqAccountFactory.sol#L47-L63):
	External calls:
	- [account.initialize(owner,algId,keyHash,dailyLimit,guardian)](contracts/src/account/DystopiqAccountFactory.sol#L61)
	Event emitted after the call(s):
	- [AccountCreated(address(account),owner,algId,keyHash)](contracts/src/account/DystopiqAccountFactory.sol#L62)

contracts/src/account/DystopiqAccountFactory.sol#L47-L63


## timestamp
Impact: Low
Confidence: Medium
 - [ ] ID-15
[DystopiqAccount.executeClassic(address,uint256,uint256,bytes)](contracts/src/account/DystopiqAccount.sol#L216-L231) uses timestamp for comparisons
	Dangerous comparisons:
	- [block.timestamp > deadline](contracts/src/account/DystopiqAccount.sol#L220)
	- [ECDSA.recover(classicDigest(to,value,deadline,n),ecdsaSig) != owner](contracts/src/account/DystopiqAccount.sol#L223)

contracts/src/account/DystopiqAccount.sol#L216-L231


 - [ ] ID-16
[DystopiqAccount.availableToday()](contracts/src/account/DystopiqAccount.sol#L233-L236) uses timestamp for comparisons
	Dangerous comparisons:
	- [block.timestamp >= dayStart + 86400](contracts/src/account/DystopiqAccount.sol#L234)

contracts/src/account/DystopiqAccount.sol#L233-L236


 - [ ] ID-17
[DystopiqAccount.authorizeSession(address,address,bytes4,uint64,uint128,uint128)](contracts/src/account/DystopiqAccount.sol#L282-L294) uses timestamp for comparisons
	Dangerous comparisons:
	- [require(bool,string)(expiry > block.timestamp,expiry in past)](contracts/src/account/DystopiqAccount.sol#L291)

contracts/src/account/DystopiqAccount.sol#L282-L294


 - [ ] ID-18
[SchemeRegistry.isActive(uint16)](contracts/src/registry/SchemeRegistry.sol#L78-L80) uses timestamp for comparisons
	Dangerous comparisons:
	- [_schemes[algId].status == Status.Active](contracts/src/registry/SchemeRegistry.sol#L79)

contracts/src/registry/SchemeRegistry.sol#L78-L80


 - [ ] ID-19
[DystopiqAccount.completeRecovery()](contracts/src/account/DystopiqAccount.sol#L360-L370) uses timestamp for comparisons
	Dangerous comparisons:
	- [r.eta == 0](contracts/src/account/DystopiqAccount.sol#L362)
	- [block.timestamp < r.eta](contracts/src/account/DystopiqAccount.sol#L363)

contracts/src/account/DystopiqAccount.sol#L360-L370


 - [ ] ID-20
[SchemeRegistry.applyChange(uint16)](contracts/src/registry/SchemeRegistry.sol#L117-L123) uses timestamp for comparisons
	Dangerous comparisons:
	- [c.eta == 0](contracts/src/registry/SchemeRegistry.sol#L119)
	- [block.timestamp < c.eta](contracts/src/registry/SchemeRegistry.sol#L120)

contracts/src/registry/SchemeRegistry.sol#L117-L123


 - [ ] ID-21
[SchemeRegistry.publicKeyLength(uint16)](contracts/src/registry/SchemeRegistry.sol#L82-L86) uses timestamp for comparisons
	Dangerous comparisons:
	- [v == address(0)](contracts/src/registry/SchemeRegistry.sol#L84)

contracts/src/registry/SchemeRegistry.sol#L82-L86


 - [ ] ID-22
[SchemeRegistry.isUsable(uint16)](contracts/src/registry/SchemeRegistry.sol#L72-L75) uses timestamp for comparisons
	Dangerous comparisons:
	- [s == Status.Active || s == Status.Deprecated](contracts/src/registry/SchemeRegistry.sol#L74)

contracts/src/registry/SchemeRegistry.sol#L72-L75


 - [ ] ID-23
[PQMultisig.execute(uint256,bytes)](contracts/src/governance/PQMultisig.sol#L125-L137) uses timestamp for comparisons
	Dangerous comparisons:
	- [block.timestamp < p.eta](contracts/src/governance/PQMultisig.sol#L130)

contracts/src/governance/PQMultisig.sol#L125-L137


 - [ ] ID-24
[SchemeRegistry._set(uint16,address,SchemeRegistry.Status)](contracts/src/registry/SchemeRegistry.sol#L140-L144) uses timestamp for comparisons
	Dangerous comparisons:
	- [_schemes[algId].status == Status.None](contracts/src/registry/SchemeRegistry.sol#L141)

contracts/src/registry/SchemeRegistry.sol#L140-L144


 - [ ] ID-25
[DystopiqAccount.executeSession(address,DystopiqAccount.Call,uint256,bytes)](contracts/src/account/DystopiqAccount.sol#L257-L278) uses timestamp for comparisons
	Dangerous comparisons:
	- [block.timestamp > deadline](contracts/src/account/DystopiqAccount.sol#L262)
	- [block.timestamp >= s.expiry](contracts/src/account/DystopiqAccount.sol#L265)
	- [ECDSA.recover(sessionDigest(key,call,sn,deadline),sig) != key](contracts/src/account/DystopiqAccount.sol#L273)

contracts/src/account/DystopiqAccount.sol#L257-L278


 - [ ] ID-26
[DystopiqAccount._rollDay()](contracts/src/account/DystopiqAccount.sol#L438-L443) uses timestamp for comparisons
	Dangerous comparisons:
	- [block.timestamp >= dayStart + 86400](contracts/src/account/DystopiqAccount.sol#L439)

contracts/src/account/DystopiqAccount.sol#L438-L443


 - [ ] ID-27
[DystopiqAccount._checkHybrid(bytes32,bytes,bytes,bytes)](contracts/src/account/DystopiqAccount.sol#L414-L418) uses timestamp for comparisons
	Dangerous comparisons:
	- [ECDSA.recover(digest,ecdsaSig) != owner](contracts/src/account/DystopiqAccount.sol#L415)
	- [keccak256(bytes)(pk) != pqKeyHash](contracts/src/account/DystopiqAccount.sol#L416)

contracts/src/account/DystopiqAccount.sol#L414-L418


 - [ ] ID-28
[DystopiqAccount.executeHybrid(DystopiqAccount.Call,uint256,DystopiqAccount.Fee,bytes,bytes,bytes)](contracts/src/account/DystopiqAccount.sol#L183-L199) uses timestamp for comparisons
	Dangerous comparisons:
	- [block.timestamp > deadline](contracts/src/account/DystopiqAccount.sol#L191)

contracts/src/account/DystopiqAccount.sol#L183-L199


 - [ ] ID-29
[DystopiqAccount.isValidSignature(bytes32,bytes)](contracts/src/account/DystopiqAccount.sol#L376-L384) uses timestamp for comparisons
	Dangerous comparisons:
	- [err != ECDSA.RecoverError.NoError || rec != owner](contracts/src/account/DystopiqAccount.sol#L380)
	- [keccak256(bytes)(pk) != pqKeyHash || ! registry.isUsable(pqAlgId)](contracts/src/account/DystopiqAccount.sol#L381)

contracts/src/account/DystopiqAccount.sol#L376-L384


## assembly
Impact: Informational
Confidence: High
 - [ ] ID-30
[Shake.xof.asm_0.absorb()](contracts/src/pq/Shake.sol#L162-L168) uses assembly
	- [INLINE ASM](contracts/src/pq/Shake.sol#L162-L168)

contracts/src/pq/Shake.sol#L162-L168


 - [ ] ID-31
[MLDSA44Verifier._pointwise(uint256,uint256)](contracts/src/pq/MLDSA44Verifier.sol#L406-L412) uses assembly
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L407-L411)

contracts/src/pq/MLDSA44Verifier.sol#L406-L412


 - [ ] ID-32
[MLDSA44Verifier._slice32(bytes,uint256)](contracts/src/pq/MLDSA44Verifier.sol#L199-L203) uses assembly
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L200-L202)

contracts/src/pq/MLDSA44Verifier.sol#L199-L203


 - [ ] ID-33
[MLDSA44Verifier._decodeT1(uint256,uint256)](contracts/src/pq/MLDSA44Verifier.sol#L286-L296) uses assembly
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L287-L295)

contracts/src/pq/MLDSA44Verifier.sol#L286-L296


 - [ ] ID-34
[MLDSA44Verifier._unpack(bytes,uint256,uint256)](contracts/src/pq/MLDSA44Verifier.sol#L219-L226) uses assembly
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L220-L225)

contracts/src/pq/MLDSA44Verifier.sol#L219-L226


 - [ ] ID-35
[Shake.xof.asm_0.rc()](contracts/src/pq/Shake.sol#L34-L60) uses assembly
	- [INLINE ASM](contracts/src/pq/Shake.sol#L34-L60)

contracts/src/pq/Shake.sol#L34-L60


 - [ ] ID-36
[MLDSA44Verifier._pack(uint256,bytes,uint256)](contracts/src/pq/MLDSA44Verifier.sol#L206-L217) uses assembly
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L207-L216)

contracts/src/pq/MLDSA44Verifier.sol#L206-L217


 - [ ] ID-37
[MLDSA44Verifier.verify(bytes,bytes,bytes)](contracts/src/pq/MLDSA44Verifier.sol#L121-L195) uses assembly
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L133-L136)
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L139-L141)
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L170-L172)
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L190-L192)

contracts/src/pq/MLDSA44Verifier.sol#L121-L195


 - [ ] ID-38
[MLDSA44Verifier._zero(uint256)](contracts/src/pq/MLDSA44Verifier.sol#L432-L436) uses assembly
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L433-L435)

contracts/src/pq/MLDSA44Verifier.sol#L432-L436


 - [ ] ID-39
[MLDSA44Verifier._mulAccPacked(uint256,bytes,uint256,uint256)](contracts/src/pq/MLDSA44Verifier.sol#L229-L238) uses assembly
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L230-L237)

contracts/src/pq/MLDSA44Verifier.sol#L229-L238


 - [ ] ID-40
[MLDSA44Verifier._rejNTTPoly(bytes32,uint256,uint256,uint256)](contracts/src/pq/MLDSA44Verifier.sol#L333-L352) uses assembly
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L338-L349)

contracts/src/pq/MLDSA44Verifier.sol#L333-L352


 - [ ] ID-41
[MLDSA44Verifier._decodeZ(uint256,uint256)](contracts/src/pq/MLDSA44Verifier.sol#L263-L283) uses assembly
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L264-L282)

contracts/src/pq/MLDSA44Verifier.sol#L263-L283


 - [ ] ID-42
[Shake.xof(uint256,bytes,uint256)](contracts/src/pq/Shake.sol#L25-L208) uses assembly
	- [INLINE ASM](contracts/src/pq/Shake.sol#L28-L207)

contracts/src/pq/Shake.sol#L25-L208


 - [ ] ID-43
[MLDSA44Verifier._sub(uint256,uint256)](contracts/src/pq/MLDSA44Verifier.sol#L423-L430) uses assembly
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L424-L429)

contracts/src/pq/MLDSA44Verifier.sol#L423-L430


 - [ ] ID-44
[MLDSA44Verifier._sampleInBall(bytes32,uint256)](contracts/src/pq/MLDSA44Verifier.sol#L301-L330) uses assembly
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L305-L327)

contracts/src/pq/MLDSA44Verifier.sol#L301-L330


 - [ ] ID-45
[Shake.xof.asm_0.bswap64()](contracts/src/pq/Shake.sol#L29-L33) uses assembly
	- [INLINE ASM](contracts/src/pq/Shake.sol#L29-L33)

contracts/src/pq/Shake.sol#L29-L33


 - [ ] ID-46
[Shake.xof.asm_0.keccakf()](contracts/src/pq/Shake.sol#L61-L160) uses assembly
	- [INLINE ASM](contracts/src/pq/Shake.sol#L61-L160)

contracts/src/pq/Shake.sol#L61-L160


 - [ ] ID-47
[MLDSA44Verifier._ntt(uint256,bytes)](contracts/src/pq/MLDSA44Verifier.sol#L356-L377) uses assembly
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L357-L376)

contracts/src/pq/MLDSA44Verifier.sol#L356-L377


 - [ ] ID-48
[MLDSA44Verifier._invNtt(uint256,bytes)](contracts/src/pq/MLDSA44Verifier.sol#L379-L404) uses assembly
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L380-L403)

contracts/src/pq/MLDSA44Verifier.sol#L379-L404


 - [ ] ID-49
[MLDSA44Verifier._useHintPack(uint256,uint256,bytes,uint256)](contracts/src/pq/MLDSA44Verifier.sol#L439-L472) uses assembly
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L440-L471)

contracts/src/pq/MLDSA44Verifier.sol#L439-L472


 - [ ] ID-50
[MLDSA44Verifier._mulAcc(uint256,uint256,uint256)](contracts/src/pq/MLDSA44Verifier.sol#L414-L421) uses assembly
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L415-L420)

contracts/src/pq/MLDSA44Verifier.sol#L414-L421


 - [ ] ID-51
[MLDSA44Verifier.expandKey(bytes,uint256)](contracts/src/pq/MLDSA44Verifier.sol#L79-L118) uses assembly
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L87-L89)
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L92-L94)
	- [INLINE ASM](contracts/src/pq/MLDSA44Verifier.sol#L107-L109)

contracts/src/pq/MLDSA44Verifier.sol#L79-L118


## cyclomatic-complexity
Impact: Informational
Confidence: High
 - [ ] ID-52
[Shake.xof.asm_0.rc()](contracts/src/pq/Shake.sol#L34-L60) has a high cyclomatic complexity (25).

contracts/src/pq/Shake.sol#L34-L60


## low-level-calls
Impact: Informational
Confidence: High
 - [ ] ID-53
Low level call in [DystopiqAccount._call(address,uint256,bytes)](contracts/src/account/DystopiqAccount.sol#L432-L436):
	- [(ok,ret) = target.call{value: value}(data)](contracts/src/account/DystopiqAccount.sol#L433)

contracts/src/account/DystopiqAccount.sol#L432-L436


 - [ ] ID-54
Low level call in [DystopiqAccount._payFee(DystopiqAccount.Fee)](contracts/src/account/DystopiqAccount.sol#L420-L430):
	- [(ok,None) = address(to).call{value: fee.amount}()](contracts/src/account/DystopiqAccount.sol#L424)

contracts/src/account/DystopiqAccount.sol#L420-L430


 - [ ] ID-55
Low level call in [PQMultisig.execute(uint256,bytes)](contracts/src/governance/PQMultisig.sol#L125-L137):
	- [(ok,ret) = p.target.call{value: p.value}(data)](contracts/src/governance/PQMultisig.sol#L134)

contracts/src/governance/PQMultisig.sol#L125-L137


## too-many-digits
Impact: Informational
Confidence: Medium
 - [ ] ID-56
[Shake.xof.asm_0.rc()](contracts/src/pq/Shake.sol#L34-L60) uses literals with too many digits:
	- [r_xof_asm_0_rc = 0x8000000080008000](contracts/src/pq/Shake.sol#L39)

contracts/src/pq/Shake.sol#L34-L60


 - [ ] ID-57
[Shake.xof.asm_0.rc()](contracts/src/pq/Shake.sol#L34-L60) uses literals with too many digits:
	- [r_xof_asm_0_rc = 0x800000000000008b](contracts/src/pq/Shake.sol#L49)

contracts/src/pq/Shake.sol#L34-L60


 - [ ] ID-58
[Shake.xof.asm_0.rc()](contracts/src/pq/Shake.sol#L34-L60) uses literals with too many digits:
	- [r_xof_asm_0_rc = 0x8000000000008003](contracts/src/pq/Shake.sol#L51)

contracts/src/pq/Shake.sol#L34-L60


 - [ ] ID-59
[Shake.xof.asm_0.rc()](contracts/src/pq/Shake.sol#L34-L60) uses literals with too many digits:
	- [r_xof_asm_0_rc = 0x80000001](contracts/src/pq/Shake.sol#L58)

contracts/src/pq/Shake.sol#L34-L60


 - [ ] ID-60
[Shake.xof.asm_0.rc()](contracts/src/pq/Shake.sol#L34-L60) uses literals with too many digits:
	- [r_xof_asm_0_rc = 0x8000000000008002](contracts/src/pq/Shake.sol#L52)

contracts/src/pq/Shake.sol#L34-L60


 - [ ] ID-61
[Shake.xof.asm_0.rc()](contracts/src/pq/Shake.sol#L34-L60) uses literals with too many digits:
	- [r_xof_asm_0_rc = 0x800000000000808a](contracts/src/pq/Shake.sol#L38)

contracts/src/pq/Shake.sol#L34-L60


 - [ ] ID-62
[MLDSA44Verifier.slitherConstructorConstantVariables()](contracts/src/pq/MLDSA44Verifier.sol#L20-L473) uses literals with too many digits:
	- [ZETAS = 0x0000000100495e020039756700396569004f062b0053df73004fe033004f066b0076b1ae00360dd50028edb000207fe4003972830070894a00088192006d3dc8004c72940041e0b40028a3d20066528a004a18a700794034000a52ee006b7d81004e9f1d001a2877002571df001649ee007611bd00492bb7002af6970022d8d50036f72a0030911e0029d13f004926730050685f002010a2003887f70011b2c3000603a4000e2bed0010b72c004a5f35001f9d1500428cd4003177f40020e61200341c1d001ad873007366810049553f003952f60062564a0065ad0500439a1c0053aa5f0030b62200087f38003b0e6d002c83da001c496e00330e2b001c5b70002ee3f100137eb90057a930003ac6ef003fd54c004eb2ea00503ee1007bb175002648b4001ef256001d90a20045a6d4002ae59b0052589c006ef1f5003f72880017510200075d59001187ba0052aca900773e9e000296d8002592ec004cff1200404ce8004aa582001e54e6004f16c1001a7e790003978f004e48170031b859005884cc001b4827005b63d0005d787a0035225e00400c7e006c09d1005bd532006bc4d300258ecb002e534c00097a6c003b8820006d285c002ca4f800337caa0014b2a0005585360028f1860055795d004af67000234a860075e8260078de660005528c007adf59000f6e17005bf3da00459b7e00628b34005dbecb001a9e7b000006d9006257c500574b3c0069a8ef002898380064b5fe007ef8f5002a4e7800120a23000154a80009b7ff00435e8700437ff8005cd5b4004dc04e004728af007f735d000c8d0d000f66d5005a6d800061ab9800185d9600437f310046829800662960004bd5790028de0600465d8d0049b0e30009b434007c0db3005a68b000409ba90064d3d50021762a0065859100246e390048c39b007bc759004f585900392db2002309230012eb6700454df20030c31c002854240013232e007faf80002dbfcb00022a0b007e832c0026587a006b337500095b76006be1cc005e061e0078e00d00628c37003da604004ae53c001f1d68006330bb007361b8005ea06c00671ac700201fc6005ba4ff0060d7720008f201006de02400080e6d0056038e00695688001e6d3e002603bd006a9dfa0007c017006dbfd40074d0bd0063e1e300519573007ab60d002867ba002decd40058018c003f4cf5000b700900427e23003cbd370027333300673957001a4b5d00196926001ef2060011c14e004c76c8003cf42f007fb19a006af66c002e1669003352d6000347600008526000741e78002f6316006f0a110007c0f100776d0b000d1ff000345824000223d40068c559005e8885002faa320023fc65005e69420051e0ed0065adb3002ca5e60079e1fe007b40640035e1dd00433aac00464ade001cfe140073f1ce0010170e0074b6d7](contracts/src/pq/MLDSA44Verifier.sol#L48)

contracts/src/pq/MLDSA44Verifier.sol#L20-L473


 - [ ] ID-63
[Shake.xof.asm_0.rc()](contracts/src/pq/Shake.sol#L34-L60) uses literals with too many digits:
	- [r_xof_asm_0_rc = 0x800000008000000a](contracts/src/pq/Shake.sol#L55)

contracts/src/pq/Shake.sol#L34-L60


 - [ ] ID-64
[Shake.xof.asm_0.rc()](contracts/src/pq/Shake.sol#L34-L60) uses literals with too many digits:
	- [r_xof_asm_0_rc = 0x8000000000008009](contracts/src/pq/Shake.sol#L43)

contracts/src/pq/Shake.sol#L34-L60


 - [ ] ID-65
[Shake.xof.asm_0.rc()](contracts/src/pq/Shake.sol#L34-L60) uses literals with too many digits:
	- [r_xof_asm_0_rc = 0x8000000080008008](contracts/src/pq/Shake.sol#L59)

contracts/src/pq/Shake.sol#L34-L60


 - [ ] ID-66
[Shake.xof.asm_0.rc()](contracts/src/pq/Shake.sol#L34-L60) uses literals with too many digits:
	- [r_xof_asm_0_rc = 0x8000000080008081](contracts/src/pq/Shake.sol#L42)

contracts/src/pq/Shake.sol#L34-L60


 - [ ] ID-67
[Shake.xof.asm_0.rc()](contracts/src/pq/Shake.sol#L34-L60) uses literals with too many digits:
	- [r_xof_asm_0_rc = 0x8000000080008081](contracts/src/pq/Shake.sol#L56)

contracts/src/pq/Shake.sol#L34-L60


 - [ ] ID-68
[Shake.xof.asm_0.rc()](contracts/src/pq/Shake.sol#L34-L60) uses literals with too many digits:
	- [r_xof_asm_0_rc = 0x8000000000000080](contracts/src/pq/Shake.sol#L53)

contracts/src/pq/Shake.sol#L34-L60


 - [ ] ID-69
[Shake.xof.asm_0.rc()](contracts/src/pq/Shake.sol#L34-L60) uses literals with too many digits:
	- [r_xof_asm_0_rc = 0x80000001](contracts/src/pq/Shake.sol#L41)

contracts/src/pq/Shake.sol#L34-L60


 - [ ] ID-70
[Shake.xof.asm_0.rc()](contracts/src/pq/Shake.sol#L34-L60) uses literals with too many digits:
	- [r_xof_asm_0_rc = 0x8000000000008089](contracts/src/pq/Shake.sol#L50)

contracts/src/pq/Shake.sol#L34-L60


 - [ ] ID-71
[Shake.xof.asm_0.rc()](contracts/src/pq/Shake.sol#L34-L60) uses literals with too many digits:
	- [r_xof_asm_0_rc = 0x8000000000008080](contracts/src/pq/Shake.sol#L57)

contracts/src/pq/Shake.sol#L34-L60


 - [ ] ID-72
[Shake.xof.asm_0.rc()](contracts/src/pq/Shake.sol#L34-L60) uses literals with too many digits:
	- [r_xof_asm_0_rc = 0x8000000a](contracts/src/pq/Shake.sol#L47)

contracts/src/pq/Shake.sol#L34-L60


## unindexed-event-address
Impact: Informational
Confidence: High
 - [ ] ID-73
Event [DystopiqAccount.RecoveryStarted(address,uint16,bytes32,uint64)](contracts/src/account/DystopiqAccount.sol#L108) has address parameters but no indexed parameters

contracts/src/account/DystopiqAccount.sol#L108


 - [ ] ID-74
Event [DystopiqAccount.RecoveryCompleted(address,uint16,bytes32)](contracts/src/account/DystopiqAccount.sol#L110) has address parameters but no indexed parameters

contracts/src/account/DystopiqAccount.sol#L110


## unused-state
Impact: Informational
Confidence: High
 - [ ] ID-75
[MLDSA44Verifier.TWO_GAMMA2](contracts/src/pq/MLDSA44Verifier.sol#L41) is never used in [MLDSA44Verifier](contracts/src/pq/MLDSA44Verifier.sol#L20-L473)

contracts/src/pq/MLDSA44Verifier.sol#L41


 - [ ] ID-76
[MLDSA44Verifier.Q](contracts/src/pq/MLDSA44Verifier.sol#L38) is never used in [MLDSA44Verifier](contracts/src/pq/MLDSA44Verifier.sol#L20-L473)

contracts/src/pq/MLDSA44Verifier.sol#L38


 - [ ] ID-77
[MLDSA44Verifier.GAMMA2](contracts/src/pq/MLDSA44Verifier.sol#L42) is never used in [MLDSA44Verifier](contracts/src/pq/MLDSA44Verifier.sol#L20-L473)

contracts/src/pq/MLDSA44Verifier.sol#L42


 - [ ] ID-78
[MLDSA44Verifier.GAMMA1](contracts/src/pq/MLDSA44Verifier.sol#L40) is never used in [MLDSA44Verifier](contracts/src/pq/MLDSA44Verifier.sol#L20-L473)

contracts/src/pq/MLDSA44Verifier.sol#L40


 - [ ] ID-79
[MLDSA44Verifier.TAU](contracts/src/pq/MLDSA44Verifier.sol#L45) is never used in [MLDSA44Verifier](contracts/src/pq/MLDSA44Verifier.sol#L20-L473)

contracts/src/pq/MLDSA44Verifier.sol#L45


 - [ ] ID-80
[MLDSA44Verifier.F](contracts/src/pq/MLDSA44Verifier.sol#L39) is never used in [MLDSA44Verifier](contracts/src/pq/MLDSA44Verifier.sol#L20-L473)

contracts/src/pq/MLDSA44Verifier.sol#L39


 - [ ] ID-81
[MLDSA44Verifier.BETA](contracts/src/pq/MLDSA44Verifier.sol#L43) is never used in [MLDSA44Verifier](contracts/src/pq/MLDSA44Verifier.sol#L20-L473)

contracts/src/pq/MLDSA44Verifier.sol#L43
