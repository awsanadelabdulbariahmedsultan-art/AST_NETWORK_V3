// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

// --- OpenZeppelin Contracts v5.1.0 (utils/Context.sol) ---
abstract contract Context {
    function _msgSender() internal view virtual returns (address) {
        return msg.sender;
    }

    function _msgData() internal view virtual returns (bytes calldata) {
        return msg.data;
    }

    function _contextSuffixLength() internal view virtual returns (uint256) {
        return 0;
    }
}

// --- OpenZeppelin Contracts v5.1.0 (access/Ownable.sol) ---
abstract contract Ownable is Context {
    address private _owner;

    error OwnableUnauthorizedAccount(address account);
    error OwnableInvalidOwner(address owner);

    event OwnershipTransferred(address indexed previousOwner, address indexed newOwner);

    constructor(address initialOwner) {
        if (initialOwner == address(0)) {
            revert OwnableInvalidOwner(address(0));
        }
        _transferOwnership(initialOwner);
    }

    modifier onlyOwner() {
        _checkOwner();
        _;
    }

    function owner() public view virtual returns (address) {
        return _owner;
    }

    function _checkOwner() internal view virtual {
        if (owner() != _msgSender()) {
            revert OwnableUnauthorizedAccount(_msgSender());
        }
    }

    function renounceOwnership() public virtual onlyOwner {
        _transferOwnership(address(0));
    }

    function transferOwnership(address newOwner) public virtual onlyOwner {
        if (newOwner == address(0)) {
            revert OwnableInvalidOwner(address(0));
        }
        _transferOwnership(newOwner);
    }

    function _transferOwnership(address newOwner) internal virtual {
        address oldOwner = _owner;
        _owner = newOwner;
        emit OwnershipTransferred(oldOwner, newOwner);
    }
}

// --- OpenZeppelin Contracts v5.1.0 (utils/introspection/IERC165.sol) ---
interface IERC165 {
    function supportsInterface(bytes4 interfaceId) external view returns (bool);
}

// --- OpenZeppelin Contracts v5.1.0 (utils/introspection/ERC165.sol) ---
abstract contract ERC165 is IERC165 {
    function supportsInterface(bytes4 interfaceId) public view virtual returns (bool) {
        return interfaceId == type(IERC165).interfaceId;
    }
}

// --- OpenZeppelin Contracts v5.1.0 (interfaces/IERC2981.sol) ---
interface IERC2981 is IERC165 {
    function royaltyInfo(uint256 tokenId, uint256 salePrice) external view returns (address receiver, uint256 royaltyAmount);
}

// --- OpenZeppelin Contracts v5.1.0 (token/common/ERC2981.sol) ---
abstract contract ERC2981 is IERC2981, ERC165 {
    struct RoyaltyInfo {
        address receiver;
        uint96 royaltyFraction;
    }

    RoyaltyInfo private _defaultRoyaltyInfo;
    mapping(uint256 tokenId => RoyaltyInfo) private _tokenRoyaltyInfo;

    error ERC2981InvalidDefaultRoyalty(uint256 numerator, uint256 denominator);
    error ERC2981InvalidDefaultRoyaltyReceiver(address receiver);
    error ERC2981InvalidTokenRoyalty(uint256 tokenId, uint256 numerator, uint256 denominator);
    error ERC2981InvalidTokenRoyaltyReceiver(address receiver);

    function supportsInterface(bytes4 interfaceId) public view virtual override(IERC165, ERC165) returns (bool) {
        return interfaceId == type(IERC2981).interfaceId || super.supportsInterface(interfaceId);
    }

    function royaltyInfo(uint256 tokenId, uint256 salePrice) public view virtual returns (address, uint256) {
        RoyaltyInfo memory royalty = _tokenRoyaltyInfo[tokenId];
        if (royalty.receiver == address(0)) {
            royalty = _defaultRoyaltyInfo;
        }
        uint256 royaltyAmount = (salePrice * royalty.royaltyFraction) / _feeDenominator();
        return (royalty.receiver, royaltyAmount);
    }

    function _feeDenominator() internal pure virtual returns (uint96) {
        return 10000;
    }

    function _setDefaultRoyalty(address receiver, uint96 feeNumerator) internal virtual {
        uint256 denominator = _feeDenominator();
        if (feeNumerator > denominator) {
            revert ERC2981InvalidDefaultRoyalty(feeNumerator, denominator);
        }
        if (receiver == address(0)) {
            revert ERC2981InvalidDefaultRoyaltyReceiver(address(0));
        }
        _defaultRoyaltyInfo = RoyaltyInfo(receiver, feeNumerator);
    }

    function _deleteDefaultRoyalty() internal virtual {
        delete _defaultRoyaltyInfo;
    }

    function _setTokenRoyalty(uint256 tokenId, address receiver, uint96 feeNumerator) internal virtual {
        uint256 denominator = _feeDenominator();
        if (feeNumerator > denominator) {
            revert ERC2981InvalidTokenRoyalty(tokenId, feeNumerator, denominator);
        }
        if (receiver == address(0)) {
            revert ERC2981InvalidTokenRoyaltyReceiver(address(0));
        }
        _tokenRoyaltyInfo[tokenId] = RoyaltyInfo(receiver, feeNumerator);
    }

    function _resetTokenRoyalty(uint256 tokenId) internal virtual {
        delete _tokenRoyaltyInfo[tokenId];
    }
}

// --- OpenZeppelin Contracts v5.1.0 (utils/Panic.sol) ---
library Panic {
    uint256 internal constant GENERIC = 0x00;
    uint256 internal constant ASSERT = 0x01;
    uint256 internal constant UNDER_OVERFLOW = 0x11;
    uint256 internal constant DIVISION_BY_ZERO = 0x12;
    uint256 internal constant ENUM_CONVERSION = 0x21;
    uint256 internal constant STORAGE_ENCODING = 0x22;
    uint256 internal constant EMPTY_ARRAY = 0x31;
    uint256 internal constant ARRAY_OUT_OF_BOUNDS = 0x32;
    uint256 internal constant RESOURCE_ERROR = 0x41;
    uint256 internal constant INVALID_INTERNAL_FUNCTION = 0x51;

    function panic(uint256 code) internal pure {
        assembly ("memory-safe") {
            mstore(0x00, 0x4e487b71)
            mstore(0x20, code)
            revert(0x1c, 0x24)
        }
    }
}

// --- OpenZeppelin Contracts v5.1.0 (utils/math/Math.sol) ---
library Math {
    enum Rounding {
        Floor,
        Ceil,
        Trunc,
        Expand
    }

    function log10(uint256 value) internal pure returns (uint256) {
        uint256 result = 0;
        unchecked {
            if (value >= 10 ** 64) { value /= 10 ** 64; result += 64; }
            if (value >= 10 ** 32) { value /= 10 ** 32; result += 32; }
            if (value >= 10 ** 16) { value /= 10 ** 16; result += 16; }
            if (value >= 10 ** 8) { value /= 10 ** 8; result += 8; }
            if (value >= 10 ** 4) { value /= 10 ** 4; result += 4; }
            if (value >= 10 ** 2) { value /= 10 ** 2; result += 2; }
            if (value >= 10 ** 1) { result += 1; }
        }
        return result;
    }

    function log256(uint256 value) internal pure returns (uint256) {
        uint256 result = 0;
        unchecked {
            if (value >> 128 > 0) { value >>= 128; result += 16; }
            if (value >> 64 > 0) { value >>= 64; result += 8; }
            if (value >> 32 > 0) { value >>= 32; result += 4; }
            if (value >> 16 > 0) { value >>= 16; result += 2; }
            if (value >> 8 > 0) { result += 1; }
        }
        return result;
    }
}

// --- OpenZeppelin Contracts v5.1.0 (utils/math/SignedMath.sol) ---
library SignedMath {
    function abs(int256 n) internal pure returns (uint256) {
        unchecked {
            return uint256(n >= 0 ? n : -n);
        }
    }
}

// --- OpenZeppelin Contracts v5.1.0 (utils/Strings.sol) ---
library Strings {
    bytes16 private constant HEX_DIGITS = "0123456789abcdef";
    uint8 private constant ADDRESS_LENGTH = 20;

    error StringsInsufficientHexLength(uint256 value, uint256 length);

    function toString(uint256 value) internal pure returns (string memory) {
        unchecked {
            uint256 length = Math.log10(value) + 1;
            string memory buffer = new string(length);
            uint256 ptr;
            assembly ("memory-safe") {
                ptr := add(buffer, add(32, length))
            }
            while (true) {
                ptr--;
                assembly ("memory-safe") {
                    mstore8(ptr, byte(mod(value, 10), HEX_DIGITS))
                }
                value /= 10;
                if (value == 0) break;
            }
            return buffer;
        }
    }

    function toStringSigned(int256 value) internal pure returns (string memory) {
        return string.concat(value < 0 ? "-" : "", toString(SignedMath.abs(value)));
    }

    function toHexString(uint256 value) internal pure returns (string memory) {
        unchecked {
            return toHexString(value, Math.log256(value) + 1);
        }
    }

    function toHexString(uint256 value, uint256 length) internal pure returns (string memory) {
        uint256 localValue = value;
        bytes memory buffer = new bytes(2 * length + 2);
        buffer[0] = "0";
        buffer[1] = "x";
        for (uint256 i = 2 * length + 1; i > 1; --i) {
            buffer[i] = HEX_DIGITS[localValue & 0xf];
            localValue >>= 4;
        }
        if (localValue != 0) {
            revert StringsInsufficientHexLength(value, length);
        }
        return string(buffer);
    }

    function toHexString(address addr) internal pure returns (string memory) {
        return toHexString(uint256(uint160(addr)), ADDRESS_LENGTH);
    }
}

// --- ERC721A v4.3.0 (IERC721A.sol) ---
interface IERC721A {
    error ApprovalCallerNotOwnerNorApproved();
    error ApprovalQueryForNonexistentToken();
    error BalanceQueryForZeroAddress();
    error MintToZeroAddress();
    error MintZeroQuantity();
    error OwnerQueryForNonexistentToken();
    error TransferCallerNotOwnerNorApproved();
    error TransferFromIncorrectOwner();
    error TransferToNonERC721ReceiverImplementer();
    error TransferToZeroAddress();
    error URIQueryForNonexistentToken();
    error MintERC2309QuantityExceedsLimit();
    error OwnershipNotInitializedForExtraData();
    error TransferFromIncorrectOwnerOrInvalidApproval();

    struct TokenOwnership {
        address addr;
        uint64 startTimestamp;
        bool burned;
        uint24 extraData;
    }

    function totalSupply() external view returns (uint256);
    function supportsInterface(bytes4 interfaceId) external view returns (bool);

    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);
    event ConsecutiveTransfer(uint256 indexed fromTokenId, uint256 toTokenId, address indexed from, address indexed to);

    function balanceOf(address owner) external view returns (uint256 balance);
    function ownerOf(uint256 tokenId) external view returns (address owner);
    function safeTransferFrom(address from, address to, uint256 tokenId, bytes calldata data) external payable;
    function safeTransferFrom(address from, address to, uint256 tokenId) external payable;
    function transferFrom(address from, address to, uint256 tokenId) external payable;
    function approve(address to, uint256 tokenId) external payable;
    function setApprovalForAll(address operator, bool approved) external;
    function getApproved(uint256 tokenId) external view returns (address operator);
    function isApprovedForAll(address owner, address operator) external view returns (bool);
    function name() external view returns (string memory);
    function symbol() external view returns (string memory);
    function tokenURI(uint256 tokenId) external view returns (string memory);
}

// --- ERC721A v4.3.0 (ERC721A.sol) ---
interface ERC721A__IERC721Receiver {
    function onERC721Received(
        address operator,
        address from,
        uint256 tokenId,
        bytes calldata data
    ) external returns (bytes4);
}

contract ERC721A is IERC721A {
    struct TokenApprovalRef {
        address value;
    }

    uint256 private constant _BITMASK_ADDRESS_DATA_ENTRY = (1 << 64) - 1;
    uint256 private constant _BITPOS_NUMBER_MINTED = 64;
    uint256 private constant _BITPOS_NUMBER_BURNED = 128;
    uint256 private constant _BITPOS_AUX = 192;
    uint256 private constant _BITMASK_AUX_COMPLEMENT = (1 << 192) - 1;
    uint256 private constant _BITPOS_START_TIMESTAMP = 160;
    uint256 private constant _BITMASK_BURNED = 1 << 224;
    uint256 private constant _BITPOS_NEXT_INITIALIZED = 225;
    uint256 private constant _BITMASK_NEXT_INITIALIZED = 1 << 225;
    uint256 private constant _BITPOS_EXTRA_DATA = 232;
    uint256 private constant _BITMASK_EXTRA_DATA_COMPLEMENT = (1 << 232) - 1;
    uint256 private constant _BITMASK_ADDRESS = (1 << 160) - 1;
    uint256 private constant _MAX_MINT_ERC2309_QUANTITY_LIMIT = 5000;
    bytes32 private constant _TRANSFER_EVENT_SIGNATURE =
        0xddf252ad1be2c89b69c2b068fc378daa952ba7f163c4a11628f55a4df523b3ef;

    uint256 private _currentIndex;
    uint256 private _burnCounter;
    string private _name;
    string private _symbol;

    mapping(uint256 => uint256) private _packedOwnerships;
    mapping(address => uint256) private _packedAddressData;
    mapping(uint256 => TokenApprovalRef) private _tokenApprovals;
    mapping(address => mapping(address => bool)) private _operatorApprovals;

    constructor(string memory name_, string memory symbol_) {
        _name = name_;
        _symbol = symbol_;
        _currentIndex = _startTokenId();
    }

    function _startTokenId() internal view virtual returns (uint256) {
        return 0;
    }

    function _nextTokenId() internal view virtual returns (uint256) {
        return _currentIndex;
    }

    /// @dev Applies a custom start index after the range is known (constructor time only).
    function _setStartIndex(uint256 newStartIndex) internal virtual {
        require(_burnCounter == 0, "Already used");
        _currentIndex = newStartIndex;
    }

    function totalSupply() public view virtual override returns (uint256) {
        unchecked {
            return _currentIndex - _burnCounter - _startTokenId();
        }
    }

    function _totalMinted() internal view virtual returns (uint256) {
        unchecked {
            return _currentIndex - _startTokenId();
        }
    }

    function _totalBurned() internal view virtual returns (uint256) {
        return _burnCounter;
    }

    function supportsInterface(bytes4 interfaceId) public view virtual override returns (bool) {
        return
            interfaceId == 0x01ffc9a7 ||
            interfaceId == 0x80ac58cd ||
            interfaceId == 0x5b5e139f;
    }

    function balanceOf(address owner) public view virtual override returns (uint256) {
        if (owner == address(0)) _revert(BalanceQueryForZeroAddress.selector);
        return _packedAddressData[owner] & _BITMASK_ADDRESS_DATA_ENTRY;
    }

    function _numberMinted(address owner) internal view returns (uint256) {
        return (_packedAddressData[owner] >> _BITPOS_NUMBER_MINTED) & _BITMASK_ADDRESS_DATA_ENTRY;
    }

    function _numberBurned(address owner) internal view returns (uint256) {
        return (_packedAddressData[owner] >> _BITPOS_NUMBER_BURNED) & _BITMASK_ADDRESS_DATA_ENTRY;
    }

    function _getAux(address owner) internal view returns (uint64) {
        return uint64(_packedAddressData[owner] >> _BITPOS_AUX);
    }

    function _setAux(address owner, uint64 aux) internal virtual {
        uint256 packed = _packedAddressData[owner];
        uint256 auxCasted;
        assembly {
            auxCasted := aux
        }
        packed = (packed & _BITMASK_AUX_COMPLEMENT) | (auxCasted << _BITPOS_AUX);
        _packedAddressData[owner] = packed;
    }

    function _packedOwnershipOf(uint256 tokenId) private view returns (uint256 packed) {
        if (_startTokenId() <= tokenId) {
            packed = _packedOwnerships[tokenId];
            if (packed & _BITMASK_BURNED == 0) {
                if (packed != 0) {
                    return packed;
                }
                if (tokenId < _currentIndex) {
                    unchecked {
                        while (packed == 0) {
                            packed = _packedOwnerships[--tokenId];
                        }
                    }
                    return packed;
                }
            }
        }
        _revert(OwnerQueryForNonexistentToken.selector);
    }

    function _unpackedOwnership(uint256 packed) private pure returns (TokenOwnership memory ownership) {
        ownership.addr = address(uint160(packed));
        ownership.startTimestamp = uint64(packed >> _BITPOS_START_TIMESTAMP);
        ownership.burned = packed & _BITMASK_BURNED != 0;
        ownership.extraData = uint24(packed >> _BITPOS_EXTRA_DATA);
    }

    function _ownershipAt(uint256 index) internal view virtual returns (TokenOwnership memory) {
        return _unpackedOwnership(_packedOwnerships[index]);
    }

    function _initializeOwnershipAt(uint256 index) internal virtual {
        if (_packedOwnerships[index] == 0) {
            _packedOwnerships[index] = _packedOwnershipOf(index);
        }
    }

    function _ownershipOf(uint256 tokenId) internal view virtual returns (TokenOwnership memory) {
        return _unpackedOwnership(_packedOwnershipOf(tokenId));
    }

    function _packOwnershipData(address owner, uint256 flags) private view returns (uint256 result) {
        assembly {
            owner := and(owner, _BITMASK_ADDRESS)
            result := or(owner, or(shl(_BITPOS_START_TIMESTAMP, timestamp()), flags))
        }
    }

    function ownerOf(uint256 tokenId) public view virtual override returns (address) {
        return address(uint160(_packedOwnershipOf(tokenId)));
    }

    function name() public view virtual override returns (string memory) {
        return _name;
    }

    function symbol() public view virtual override returns (string memory) {
        return _symbol;
    }

    function tokenURI(uint256 tokenId) public view virtual override returns (string memory) {
        if (!_exists(tokenId)) _revert(URIQueryForNonexistentToken.selector);
        string memory baseURI = _baseURI();
        return bytes(baseURI).length != 0 ? string(abi.encodePacked(baseURI, _toString(tokenId))) : '';
    }

    function _baseURI() internal view virtual returns (string memory) {
        return '';
    }

    function approve(address to, uint256 tokenId) public payable virtual override {
        address owner = ownerOf(tokenId);
        if (_msgSenderERC721A() != owner)
            if (!isApprovedForAll(owner, _msgSenderERC721A())) {
                _revert(ApprovalCallerNotOwnerNorApproved.selector);
            }
        _tokenApprovals[tokenId].value = to;
        emit Approval(owner, to, tokenId);
    }

    function getApproved(uint256 tokenId) public view virtual override returns (address) {
        if (!_exists(tokenId)) _revert(ApprovalQueryForNonexistentToken.selector);
        return _tokenApprovals[tokenId].value;
    }

    function setApprovalForAll(address operator, bool approved) public virtual override {
        _operatorApprovals[_msgSenderERC721A()][operator] = approved;
        emit ApprovalForAll(_msgSenderERC721A(), operator, approved);
    }

    function isApprovedForAll(address owner, address operator) public view virtual override returns (bool) {
        return _operatorApprovals[owner][operator];
    }

    function _exists(uint256 tokenId) internal view virtual returns (bool) {
        return
            _startTokenId() <= tokenId &&
            tokenId < _currentIndex &&
            _packedOwnerships[tokenId] & _BITMASK_BURNED == 0;
    }

    function _isSenderApprovedOrOwner(
        address approvedAddress,
        address owner,
        address msgSender
    ) private pure returns (bool result) {
        assembly {
            result := or(eq(msgSender, owner), eq(msgSender, approvedAddress))
        }
    }

    function _getApprovedSlotAndAddress(uint256 tokenId)
        private
        view
        returns (uint256 approvedAddressSlot, address approvedAddress)
    {
        TokenApprovalRef storage tokenApproval = _tokenApprovals[tokenId];
        assembly {
            approvedAddressSlot := tokenApproval.slot
            approvedAddress := sload(approvedAddressSlot)
        }
    }

    function transferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public payable virtual override {
        uint256 prevOwnershipPacked = _packedOwnershipOf(tokenId);
        if (address(uint160(prevOwnershipPacked)) != from) _revert(TransferFromIncorrectOwner.selector);

        (uint256 approvedAddressSlot, address approvedAddress) = _getApprovedSlotAndAddress(tokenId);

        if (!_isSenderApprovedOrOwner(approvedAddress, from, _msgSenderERC721A()))
            if (!isApprovedForAll(from, _msgSenderERC721A())) _revert(TransferCallerNotOwnerNorApproved.selector);

        if (to == address(0)) _revert(TransferToZeroAddress.selector);

        _beforeTokenTransfers(from, to, tokenId, 1);

        assembly {
            if approvedAddress {
                sstore(approvedAddressSlot, 0)
            }
        }

        unchecked {
            --_packedAddressData[from];
            ++_packedAddressData[to];

            _packedOwnerships[tokenId] = _packOwnershipData(
                to,
                _BITMASK_NEXT_INITIALIZED | _nextExtraData(from, to, prevOwnershipPacked)
            );

            if (prevOwnershipPacked & _BITMASK_NEXT_INITIALIZED == 0) {
                uint256 nextTokenId = tokenId + 1;
                if (_packedOwnerships[nextTokenId] == 0) {
                    if (nextTokenId != _currentIndex) {
                        _packedOwnerships[nextTokenId] = prevOwnershipPacked;
                    }
                }
            }
        }

        uint256 toMasked = uint256(uint160(to)) & _BITMASK_ADDRESS;
        assembly {
            log4(
                0,
                0,
                _TRANSFER_EVENT_SIGNATURE,
                and(from, _BITMASK_ADDRESS),
                toMasked,
                tokenId
            )
        }
        if (toMasked == 0) _revert(TransferToZeroAddress.selector);

        _afterTokenTransfers(from, to, tokenId, 1);
    }

    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId
    ) public payable virtual override {
        safeTransferFrom(from, to, tokenId, '');
    }

    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes memory _data
    ) public payable virtual override {
        transferFrom(from, to, tokenId);
        if (to.code.length != 0)
            if (!_checkContractOnERC721Received(from, to, tokenId, _data)) {
                _revert(TransferToNonERC721ReceiverImplementer.selector);
            }
    }

    function _beforeTokenTransfers(
        address from,
        address to,
        uint256 startTokenId,
        uint256 quantity
    ) internal virtual {}

    function _afterTokenTransfers(
        address from,
        address to,
        uint256 startTokenId,
        uint256 quantity
    ) internal virtual {}

    function _checkContractOnERC721Received(
        address from,
        address to,
        uint256 tokenId,
        bytes memory _data
    ) private returns (bool) {
        try ERC721A__IERC721Receiver(to).onERC721Received(_msgSenderERC721A(), from, tokenId, _data) returns (
            bytes4 retval
        ) {
            return retval == ERC721A__IERC721Receiver(to).onERC721Received.selector;
        } catch (bytes memory reason) {
            if (reason.length == 0) {
                _revert(TransferToNonERC721ReceiverImplementer.selector);
            } else {
                assembly {
                    revert(add(32, reason), mload(reason))
                }
            }
        }
    }

    function _mint(address to, uint256 quantity) internal virtual {
        uint256 startTokenId = _currentIndex;
        if (quantity == 0) _revert(MintZeroQuantity.selector);

        _beforeTokenTransfers(address(0), to, startTokenId, quantity);

        unchecked {
            _packedAddressData[to] += quantity * ((1 << _BITPOS_NUMBER_MINTED) | 1);
            _packedOwnerships[startTokenId] = _packOwnershipData(
                to,
                _nextExtraData(address(0), to, 0)
            );

            uint256 toMasked;
            uint256 end = startTokenId + quantity;

            assembly {
                toMasked := and(to, _BITMASK_ADDRESS)
                log4(0, 0, _TRANSFER_EVENT_SIGNATURE, 0, toMasked, startTokenId)
                for {
                    let tokenId := add(startTokenId, 1)
                } iszero(eq(tokenId, end)) {
                    tokenId := add(tokenId, 1)
                } {
                    log4(0, 0, _TRANSFER_EVENT_SIGNATURE, 0, toMasked, tokenId)
                }
            }
            if (toMasked == 0) _revert(TransferToZeroAddress.selector);

            _currentIndex = end;
        }
        _afterTokenTransfers(address(0), to, startTokenId, quantity);
    }

    function _mintERC2309(address to, uint256 quantity) internal virtual {
        uint256 startTokenId = _currentIndex;
        if (to == address(0)) _revert(MintToZeroAddress.selector);
        if (quantity == 0) _revert(MintZeroQuantity.selector);
        if (quantity > _MAX_MINT_ERC2309_QUANTITY_LIMIT) _revert(MintERC2309QuantityExceedsLimit.selector);

        _beforeTokenTransfers(address(0), to, startTokenId, quantity);

        unchecked {
            _packedAddressData[to] += quantity * ((1 << _BITPOS_NUMBER_MINTED) | 1);
            _packedOwnerships[startTokenId] = _packOwnershipData(
                to,
                _nextExtraData(address(0), to, 0)
            );

            emit ConsecutiveTransfer(startTokenId, startTokenId + quantity - 1, address(0), to);

            _currentIndex = startTokenId + quantity;
        }
        _afterTokenTransfers(address(0), to, startTokenId, quantity);
    }

    function _safeMint(address to, uint256 quantity) internal virtual {
        _safeMint(to, quantity, '');
    }

    function _safeMint(
        address to,
        uint256 quantity,
        bytes memory _data
    ) internal virtual {
        _mint(to, quantity);
        unchecked {
            if (to.code.length != 0) {
                uint256 end = _currentIndex;
                uint256 index = end - quantity;
                do {
                    if (!_checkContractOnERC721Received(address(0), to, index++, _data)) {
                        _revert(TransferToNonERC721ReceiverImplementer.selector);
                    }
                } while (index < end);
                if (_currentIndex != end) revert();
            }
        }
    }

    function _burn(uint256 tokenId) internal virtual {
        _burn(tokenId, false);
    }

    function _burn(uint256 tokenId, bool approvalCheck) internal virtual {
        uint256 prevOwnershipPacked = _packedOwnershipOf(tokenId);
        address from = address(uint160(prevOwnershipPacked));

        (uint256 approvedAddressSlot, address approvedAddress) = _getApprovedSlotAndAddress(tokenId);

        if (approvalCheck) {
            if (!_isSenderApprovedOrOwner(approvedAddress, from, _msgSenderERC721A()))
                if (!isApprovedForAll(from, _msgSenderERC721A())) _revert(TransferCallerNotOwnerNorApproved.selector);
        }

        _beforeTokenTransfers(from, address(0), tokenId, 1);

        assembly {
            if approvedAddress {
                sstore(approvedAddressSlot, 0)
            }
        }

        unchecked {
            _packedAddressData[from] += (1 << _BITPOS_NUMBER_BURNED) - 1;
            _packedOwnerships[tokenId] = _packOwnershipData(
                from,
                (_BITMASK_BURNED | _BITMASK_NEXT_INITIALIZED) | _nextExtraData(from, address(0), prevOwnershipPacked)
            );

            if (prevOwnershipPacked & _BITMASK_NEXT_INITIALIZED == 0) {
                uint256 nextTokenId = tokenId + 1;
                if (_packedOwnerships[nextTokenId] == 0) {
                    if (nextTokenId != _currentIndex) {
                        _packedOwnerships[nextTokenId] = prevOwnershipPacked;
                    }
                }
            }
        }

        emit Transfer(from, address(0), tokenId);
        _afterTokenTransfers(from, address(0), tokenId, 1);

        unchecked {
            _burnCounter++;
        }
    }

    function _setExtraDataAt(uint256 index, uint24 extraData) internal virtual {
        uint256 packed = _packedOwnerships[index];
        if (packed == 0) _revert(OwnershipNotInitializedForExtraData.selector);
        uint256 extraDataCasted;
        assembly {
            extraDataCasted := extraData
        }
        packed = (packed & _BITMASK_EXTRA_DATA_COMPLEMENT) | (extraDataCasted << _BITPOS_EXTRA_DATA);
        _packedOwnerships[index] = packed;
    }

    function _extraData(
        address from,
        address to,
        uint24 previousExtraData
    ) internal view virtual returns (uint24) {}

    function _nextExtraData(
        address from,
        address to,
        uint256 prevOwnershipPacked
    ) private view returns (uint256) {
        uint24 extraData = uint24(prevOwnershipPacked >> _BITPOS_EXTRA_DATA);
        return uint256(_extraData(from, to, extraData)) << _BITPOS_EXTRA_DATA;
    }

    function _msgSenderERC721A() internal view virtual returns (address) {
        return msg.sender;
    }

    function _toString(uint256 value) internal pure virtual returns (string memory str) {
        assembly {
            let m := add(mload(0x40), 0xa0)
            mstore(0x40, m)
            str := sub(m, 0x20)
            mstore(str, 0)
            let end := str
            let temp := value
            for {} 1 {} {
                str := sub(str, 1)
                mstore8(str, add(48, mod(temp, 10)))
                temp := div(temp, 10)
                if iszero(temp) { break }
            }
            let length := sub(end, str)
            str := sub(str, 0x20)
            mstore(str, length)
        }
    }

    function _revert(bytes4 errorSelector) internal pure {
        assembly {
            mstore(0x00, errorSelector)
            revert(0x00, 0x04)
        }
    }
}

// --- Chainlink AggregatorV3Interface ---
interface AggregatorV3Interface {
    function latestRoundData()
        external
        view
        returns (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        );
    function decimals() external view returns (uint8);
}

/**
 * @title AWSAN SULTAN ART (ASA) - Gold-Indexed, 12-Network Sovereign Contract (v18)
 * @author ENG. AWSAN ADEL ABDULBARI AHMED SULTAN
 * @notice Official Repository: https://github.com/awsanadelabdulbariahmedsultan-art/ASA-AWSAN-SULTAN-ART-NFT
 *
 *  ONE FILE = ONE NETWORK. This copy is dedicated to: Base (chainId 8453)
 *  Token range reserved for this network: 5000 .. 9999  (5000 pieces)
 */
contract AwsanSultanArtSovereign is ERC721A, ERC2981, Ownable {
    using Strings for uint256;

    // =====================================================================
    // 1. Identity of THIS chain copy (compile-time constants)
    // =====================================================================
    string  public constant CHAIN_LABEL       = "Base";
    uint256 public constant CHAIN_ID_EXPECTED = 8453;
    uint256 public constant FIRST_TOKEN_ID    = 5000;
    uint256 public constant LAST_TOKEN_ID     = 9999;
    uint256 public constant CHAIN_SUPPLY      = 5000;
    uint256 public constant RESERVE_SUPPLY    = 2000;
    uint256 public constant SALE_SUPPLY       = 3000;
    uint256 public constant PHASE_QUOTA       = 600;
    uint8   public constant TOTAL_PHASES      = 5;
    uint256 public constant NETWORKS_TOTAL    = 12;
    string  public constant NATIVE_SYMBOL     = "ETH";

    // =====================================================================
    // 2. Fixed beneficiaries
    // =====================================================================
    /// @notice The vault that receives the first 2000 pieces (IDs 5000..6999) of this network.
    address public constant RESERVE_WALLET    = 0x80d115894E32F717b8E2d0f95B1f67553033b285;
    /// @notice Primary commission (7.5%) + secondary royalty (7.5%) receiver.
    address public constant COMMISSION_WALLET = 0x1351E16EBa19B650ca401cb140c76f07516BE541;
    /// @notice 750 / 10000 = 7.5% (primary cut and ERC-2981 royalty share one rate).
    uint96  public constant COMMISSION_BPS    = 750;

    // =====================================================================
    // 3. Mutable operational state
    // =====================================================================
    address public treasury;                 // receives the remaining 92.5% of primary sales
    uint8   public globalPhase = 1;          // shared phase of all 12 networks (1..5)
    uint256 public reservedMinted;           // ids already handed to the vault (0..2000)
    bool    public reserveComplete;          // true once all 2000 are in the vault
    bool    public publicSaleOpen = true;    // sale is live from deploy (auto-open)
    bool    public tradingLocked;            // false => transferable/ listable immediately
    uint256 public maxPerTx   = 5;
    uint256 public maxPerWallet = 10;        // per wallet, per phase
    uint256 public feedMaxAge = 3 hours;     // stale-oracle guard

    /// @dev phase => local sold counter (maxes at PHASE_QUOTA)
    mapping(uint8 => uint256) public soldInPhase;
    /// @dev phase => wallet => minted in that phase
    mapping(uint8 => mapping(address => uint256)) public mintedInPhase;

    /// @dev gold weight of every phase, in milli-grams (100 = 0.100 g)
    uint32[5] public phaseMilliGrams;

    // Gold / FX indexing
    uint256 public goldUsdPerGram;           // 1e18 USD per gram (manual anchor)
    address public goldFeed;                 // optional XAU/USD per ounce feed (0 = manual)
    address public nativeFeed;               // Chainlink NATIVE/USD feed (0 = manual)
    uint256 public nativeUsdFallback;        // 1e18 USD per native coin (manual fallback)

    // Metadata
    string  private _baseTokenURI;           // e.g. ipfs://CID/  -> tokenURI = base + id + ".json"
    string  public  contractMetadataURI;     // collection-level JSON (contractURI)
    bytes32 public  provenanceHash;

    uint256 private _lock = 1;

    // =====================================================================
    // 4. Events
    // =====================================================================
    event Reserved(address indexed to, uint256 indexed first_token, uint256 quantity);
    event Minted(address indexed buyer, uint8 indexed phase, uint256 quantity, uint256 unit_wei, uint256 unit_usd);
    event PhaseAdvanced(uint8 from_phase, uint8 to_phase, uint256 timestamp);
    event PhaseForced(uint8 from_phase, uint8 to_phase, uint256 timestamp);
    event GoldAnchorSet(uint256 usd_per_gram);
    event TreasurySet(address treasury);
    event BaseURISet(string uri);
    event ContractURISet(string uri);

    // =====================================================================
    // 5. Guards
    // =====================================================================
    modifier nonReentrant() {
        require(_lock == 1, "Reentrant");
        _lock = 2;
        _;
        _lock = 1;
    }

    // =====================================================================
    // 6. Construction: sale opens here, automatically
    // =====================================================================
    constructor() ERC721A("AWSAN SULTAN ART", "ASA") Ownable(msg.sender) {
        if (CHAIN_ID_EXPECTED != 0) {
            require(block.chainid == CHAIN_ID_EXPECTED, "Wrong network");
        }
        require(SALE_SUPPLY == uint256(TOTAL_PHASES) * PHASE_QUOTA, "Bad phase split");
        require(RESERVE_SUPPLY + SALE_SUPPLY == CHAIN_SUPPLY, "Bad supply split");

        treasury = 0x35CB55c9EdC4a551aBF109E1d4A7497bF440110d;
        publicSaleOpen = true;                       // <-- live immediately
        nativeFeed = address(0x71041dddad3595F9CEd3DcCFBe3D1F4b0a16Bb70);
        nativeUsdFallback = 1478000000000000000000;
        goldUsdPerGram = 121570000000000000000;

        phaseMilliGrams[0] = 100;   // 0.10 g
        phaseMilliGrams[1] = 200;   // 0.20 g
        phaseMilliGrams[2] = 400;   // 0.40 g
        phaseMilliGrams[3] = 800;   // 0.80 g
        phaseMilliGrams[4] = 1600;  // 1.60 g

        _setDefaultRoyalty(COMMISSION_WALLET, COMMISSION_BPS);
    }

    // =====================================================================
    // 7. Numbering
    // =====================================================================
    function _startTokenId() internal view virtual override returns (uint256) {
        return FIRST_TOKEN_ID;
    }

    /// @notice Full identity of this copy, so you can never mix two networks up.
    function chainInfo()
        external
        pure
        returns (string memory label, uint256 chain_id, uint256 first_id, uint256 last_id,
                 uint256 supply, uint256 reserve, uint256 phase_quota)
    {
        return (CHAIN_LABEL, CHAIN_ID_EXPECTED, FIRST_TOKEN_ID, LAST_TOKEN_ID,
                CHAIN_SUPPLY, RESERVE_SUPPLY, PHASE_QUOTA);
    }

    /// @notice Inclusive id window of one phase (phase 0 = the 2000-piece vault reserve).
    function phaseWindow(uint8 phase) public pure returns (uint256 from_id, uint256 to_id) {
        require(phase <= TOTAL_PHASES, "Bad phase");
        if (phase == 0) return (FIRST_TOKEN_ID, FIRST_TOKEN_ID + RESERVE_SUPPLY - 1);
        from_id = FIRST_TOKEN_ID + RESERVE_SUPPLY + uint256(phase - 1) * PHASE_QUOTA;
        to_id = from_id + PHASE_QUOTA - 1;
    }

    /// @notice Which phase a token was minted in. Pure maths: the id itself carries it.
    function phaseOfToken(uint256 tokenId) public pure returns (uint8) {
        require(tokenId >= FIRST_TOKEN_ID && tokenId <= LAST_TOKEN_ID, "Out of range");
        uint256 offset = tokenId - FIRST_TOKEN_ID;
        if (offset < RESERVE_SUPPLY) return 0;
        uint256 sold = offset - RESERVE_SUPPLY;
        uint256 p = sold / PHASE_QUOTA + 1;
        return p > TOTAL_PHASES ? TOTAL_PHASES : uint8(p);
    }

    // =====================================================================
    // 8. Gold and FX maths (Live Dynamic Re-Valuation)
    // =====================================================================
    function _safeDecimals(address feed) private view returns (uint8) {
        (bool ok, bytes memory data) = feed.staticcall(
            abi.encodeWithSelector(AggregatorV3Interface.decimals.selector)
        );
        if (!ok || data.length < 32) return 0;
        uint256 v = abi.decode(data, (uint256));
        if (v > 36) return 0;
        return uint8(v);
    }

    function _readFeed18(address feed) private view returns (bool okRead, uint256 value18) {
        (bool ok, bytes memory data) = feed.staticcall(
            abi.encodeWithSelector(AggregatorV3Interface.latestRoundData.selector)
        );
        if (!ok || data.length < 160) return (false, 0);

        int256 answer;
        uint256 updatedAt;
        assembly {
            answer := mload(add(data, 0x40))
            updatedAt := mload(add(data, 0x80))
        }
        if (answer <= 0) return (false, 0);
        if (updatedAt == 0 || block.timestamp > updatedAt + feedMaxAge) return (false, 0);

        uint8 d = _safeDecimals(feed);
        uint256 v = uint256(answer);
        if (d == 18) return (true, v);
        if (d < 18) return (true, v * (10 ** (18 - d)));
        return (true, v / (10 ** (d - 18)));
    }

    /// @notice Live gold price in USD per gram (1e18). Falls back to the manual anchor.
    function goldUsdPerGramNow() public view returns (uint256) {
        address feed = goldFeed;
        if (feed != address(0)) {
            (bool ok, uint256 usdPerOunce) = _readFeed18(feed);
            if (ok && usdPerOunce > 0) {
                return (usdPerOunce * 1e18) / 31_103_476_800_000_000_000; // 1 troy ounce = 31.1034768 g
            }
        }
        return goldUsdPerGram;
    }

    /// @notice Live native-coin price in USD (1e18), sanity-bounded, with manual fallback.
    function nativeUsdNow() public view returns (uint256) {
        address feed = nativeFeed;
        if (feed != address(0)) {
            (bool ok, uint256 v) = _readFeed18(feed);
            if (ok && v >= 1e16 && v <= 1e24) return v;
        }
        require(nativeUsdFallback > 0, "No native price");
        return nativeUsdFallback;
    }

    /// @notice Price of ONE piece of a phase, in USD (1e18).
    function unitPriceUsd(uint8 phase) public view returns (uint256) {
        require(phase >= 1 && phase <= TOTAL_PHASES, "Bad phase");
        return (uint256(phaseMilliGrams[phase - 1]) * goldUsdPerGramNow()) / 1000;
    }

    /// @notice Price of ONE piece of a phase, in wei of the native coin.
    function unitPriceWei(uint8 phase) public view returns (uint256) {
        return (unitPriceUsd(phase) * 1e18) / nativeUsdNow();
    }

    /// @notice Live floor value of ANY piece (including the 2,000 vault reserve pieces 5000..6999):
    ///         follows the ACTIVE global phase and live gold price automatically in real time.
    function tokenValuationUsd(uint256 tokenId) external view returns (uint256) {
        require(tokenId >= FIRST_TOKEN_ID && tokenId <= LAST_TOKEN_ID, "Out of range");
        return unitPriceUsd(globalPhase);
    }

    /// @notice Live floor value of ANY piece in ETH (wei), synced with live gold & ETH feeds.
    function tokenValuationWei(uint256 tokenId) external view returns (uint256) {
        require(tokenId >= FIRST_TOKEN_ID && tokenId <= LAST_TOKEN_ID, "Out of range");
        return unitPriceWei(globalPhase);
    }

    /// @notice Value of a piece priced at the gold weight of the phase it was MINTED in.
    ///         (For vault reserve pieces phase 0, returns active global phase value).
    function tokenPhaseValueUsd(uint256 tokenId) external view returns (uint256) {
        uint8 p = phaseOfToken(tokenId);
        if (p == 0) return unitPriceUsd(globalPhase);
        return unitPriceUsd(p);
    }

    // =====================================================================
    // 9. Reserve: first 2000 ids -> vault, in batches the chain can afford
    // =====================================================================
    function reserveMint(uint256 quantity) external onlyOwner {
        require(!reserveComplete, "Reserve done");
        require(quantity >= 1 && quantity <= 250, "Batch 1..250");
        require(reservedMinted + quantity <= RESERVE_SUPPLY, "Reserve cap");

        uint256 from = _nextTokenId();
        _mint(RESERVE_WALLET, quantity);

        reservedMinted += quantity;
        if (reservedMinted == RESERVE_SUPPLY) reserveComplete = true;
        emit Reserved(RESERVE_WALLET, from, quantity);
    }

    // =====================================================================
    // 10. Primary sale
    // =====================================================================
    /**
     * @param quantity        pieces to buy (1..maxPerTx)
     * @param maxUnitPriceWei slippage guard: revert if the gold/FX price moved above this
     *                        per-piece price. Pass 0 to accept any price.
     */
    function mint(uint256 quantity, uint256 maxUnitPriceWei)
        external
        payable
        nonReentrant
        returns (uint256 firstTokenId)
    {
        require(publicSaleOpen, "Sale closed");
        require(reserveComplete, "Vault reserve pending");
        require(quantity >= 1 && quantity <= maxPerTx, "Bad quantity");

        uint8 p = globalPhase;
        require(p >= 1 && p <= TOTAL_PHASES, "No active phase");

        uint256 sold = soldInPhase[p];
        require(sold + quantity <= PHASE_QUOTA, "Phase quota finished - waiting global sync");
        require(mintedInPhase[p][msg.sender] + quantity <= maxPerWallet, "Wallet cap");
        require(_nextTokenId() + quantity <= LAST_TOKEN_ID + 1, "Network supply exhausted");

        uint256 unitWei = unitPriceWei(p);
        if (maxUnitPriceWei != 0) require(unitWei <= maxUnitPriceWei, "Price moved");
        uint256 total = unitWei * quantity;
        require(msg.value >= total, "Underpaid");

        firstTokenId = _nextTokenId();
        soldInPhase[p] = sold + quantity;
        mintedInPhase[p][msg.sender] += quantity;
        _mint(msg.sender, quantity);

        uint256 commission = (total * COMMISSION_BPS) / 10_000;
        if (commission > 0) {
            (bool okCommission, ) = COMMISSION_WALLET.call{value: commission}("");
            require(okCommission, "Commission transfer failed");
        }
        uint256 refund = msg.value - total;
        if (refund > 0) {
            (bool okRefund, ) = msg.sender.call{value: refund}("");
            require(okRefund, "Refund failed");
        }

        emit Minted(msg.sender, p, quantity, unitWei, unitPriceUsd(p));
    }

    /// @notice Everything a buyer or your portal needs before signing.
    function quoteMint(uint256 quantity)
        external
        view
        returns (uint256 unit_wei, uint256 total_wei, uint256 unit_usd,
                 uint8 phase, uint256 remaining_in_phase)
    {
        phase = globalPhase;
        unit_usd = unitPriceUsd(phase);
        unit_wei = (unit_usd * 1e18) / nativeUsdNow();
        total_wei = unit_wei * quantity;
        uint256 s = soldInPhase[phase];
        remaining_in_phase = s >= PHASE_QUOTA ? 0 : PHASE_QUOTA - s;
    }

    // =====================================================================
    // 11. Global phase engine
    // =====================================================================
    /// @notice Local readiness: this network has sold its full quota of the active phase.
    function canAdvance() public view returns (bool) {
        uint8 p = globalPhase;
        return p < TOTAL_PHASES && soldInPhase[p] >= PHASE_QUOTA;
    }

    function setGlobalPhase(uint8 newPhase) external onlyOwner {
        uint8 cur = globalPhase;
        require(newPhase == cur + 1 && newPhase <= TOTAL_PHASES, "Step +1 only");
        require(soldInPhase[cur] >= PHASE_QUOTA, "Local quota not finished");
        globalPhase = newPhase;
        emit PhaseAdvanced(cur, newPhase, block.timestamp);
    }

    function forceGlobalPhase(uint8 newPhase) external onlyOwner {
        uint8 cur = globalPhase;
        require(newPhase == cur + 1 && newPhase <= TOTAL_PHASES, "Step +1 only");
        globalPhase = newPhase;
        emit PhaseForced(cur, newPhase, block.timestamp);
    }

    /// @notice One-glance snapshot for the sync script and the portal.
    function syncStatus()
        external
        view
        returns (uint8 phase, uint256 sold_local, uint256 quota, uint256 remaining,
                 bool ready_to_advance, bool reserve_done, uint256 next_token_id)
    {
        phase = globalPhase;
        sold_local = soldInPhase[phase];
        quota = PHASE_QUOTA;
        remaining = sold_local >= quota ? 0 : quota - sold_local;
        ready_to_advance = canAdvance();
        reserve_done = reserveComplete;
        next_token_id = _nextTokenId();
    }

    // =====================================================================
    // 12. Views used by the portal
    // =====================================================================
    function totalMintedLocal() external view returns (uint256) {
        return _totalMinted();
    }

    function config()
        external
        view
        returns (address treasury_, bool sale_open, bool reserve_done, bool trading_locked_,
                 uint256 max_per_tx_, uint256 max_per_wallet_, uint256 gold_usd_per_gram_,
                 uint256 native_usd_, string memory native_symbol_)
    {
        return (treasury, publicSaleOpen, reserveComplete, tradingLocked,
                maxPerTx, maxPerWallet, goldUsdPerGramNow(), nativeUsdNow(), NATIVE_SYMBOL);
    }

    function contractURI() external view returns (string memory) {
        return contractMetadataURI;
    }

    function tokenURI(uint256 tokenId) public view virtual override returns (string memory) {
        if (!_exists(tokenId)) _revert(IERC721A.URIQueryForNonexistentToken.selector);
        if (bytes(_baseTokenURI).length == 0) return "";
        return string(abi.encodePacked(_baseTokenURI, tokenId.toString(), ".json"));
    }

    function _baseURI() internal view virtual override returns (string memory) {
        return _baseTokenURI;
    }

    // =====================================================================
    // 13. Administration
    // =====================================================================
    function setPublicSaleOpen(bool open) external onlyOwner {
        publicSaleOpen = open;
    }

    function setTradingLocked(bool locked) external onlyOwner {
        tradingLocked = locked;
    }

    function setMaxPerTx(uint256 value) external onlyOwner {
        require(value >= 1 && value <= 50, "Out of range");
        maxPerTx = value;
    }

    function setMaxPerWallet(uint256 value) external onlyOwner {
        require(value >= 1, "Out of range");
        maxPerWallet = value;
    }

    function setTreasury(address value) external onlyOwner {
        require(value != address(0), "Zero");
        treasury = value;
        emit TreasurySet(value);
    }

    function setBaseURI(string calldata uri) external onlyOwner {
        _baseTokenURI = uri;
        emit BaseURISet(uri);
    }

    function setContractURI(string calldata uri) external onlyOwner {
        contractMetadataURI = uri;
        emit ContractURISet(uri);
    }

    function setProvenance(bytes32 hash) external onlyOwner {
        provenanceHash = hash;
    }

    function setGoldUsdPerGram(uint256 usd_per_gram) external onlyOwner {
        require(usd_per_gram > 0, "Zero");
        goldUsdPerGram = usd_per_gram;
        emit GoldAnchorSet(usd_per_gram);
    }

    function setGoldFeed(address feed) external onlyOwner {
        goldFeed = feed;
    }

    function setNativeFeed(address feed) external onlyOwner {
        nativeFeed = feed;
    }

    function setNativeUsdFallback(uint256 usd_per_coin) external onlyOwner {
        require(usd_per_coin > 0, "Zero");
        nativeUsdFallback = usd_per_coin;
    }

    function setPhaseMilliGrams(uint8 phase, uint32 milli_grams) external onlyOwner {
        require(phase >= 1 && phase <= TOTAL_PHASES, "Bad phase");
        require(milli_grams > 0, "Zero");
        phaseMilliGrams[phase - 1] = milli_grams;
    }

    function setFeedMaxAge(uint256 seconds_) external onlyOwner {
        require(seconds_ >= 5 minutes && seconds_ <= 7 days, "Out of range");
        feedMaxAge = seconds_;
    }

    /// @notice Sweeps the 92.5% keeper share of primary sales to the treasury.
    function withdraw() external onlyOwner nonReentrant {
        uint256 balance = address(this).balance;
        require(balance > 0, "Empty");
        (bool ok, ) = payable(treasury).call{value: balance}("");
        require(ok, "Withdraw failed");
    }

    // =====================================================================
    // 14. ERC-721 plumbing
    // =====================================================================
    function _beforeTokenTransfers(address from, address to, uint256, uint256)
        internal
        virtual
        override
    {
        if (tradingLocked && from != address(0) && to != address(0)) {
            revert("Trading locked");
        }
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        virtual
        override(ERC721A, ERC2981)
        returns (bool)
    {
        return ERC721A.supportsInterface(interfaceId) || ERC2981.supportsInterface(interfaceId);
    }
}
