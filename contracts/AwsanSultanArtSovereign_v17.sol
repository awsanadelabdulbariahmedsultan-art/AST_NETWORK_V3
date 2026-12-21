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
 * @title AWSAN SULTAN ART (ASA) - Gold-Indexed Progressive Multi-Chain Sovereign Contract (v17)
 * @author ENG. AWSAN ADEL ABDULBARI AHMED SULTAN
 * @notice Official Repository: https://github.com/awsanadelabdulbariahmedsultan-art/ASA-AWSAN-SULTAN-ART-NFT
 * @notice v17 is v16 with the execution-critical defects removed:
 *         1. Per-chain start index is applied to ERC721A before any mint (v16 minted 0..N on every chain).
 *         2. Phase is derived only from the real token id (v16 added chainStartTokenId twice).
 *         3. maxPerWallet is enforced per wallet and excess ETH is refunded.
 *         4. Mints, allocations and withdrawals are non-reentrant.
 *         5. Reveal support, single-token metadata refresh and range-based marketplace flags.
 *         6. Royalty tiers are valued in USD, so they behave the same on all 12 networks.
 */
contract AwsanSultanArtSovereign is ERC721A, ERC2981, Ownable {
    using Strings for uint256;

    // ---------------------------------------------------------------------
    // Official provenance and global constants
    // ---------------------------------------------------------------------
    string public constant CREATOR_LEGAL_NAME = "ENG. AWSAN ADEL ABDULBARI AHMED SULTAN";
    string public constant OFFICIAL_REPOSITORY =
        "https://github.com/awsanadelabdulbariahmedsultan-art/ASA-AWSAN-SULTAN-ART-NFT";
    uint256 public constant GLOBAL_MAX_SUPPLY = 45000;
    uint256 public constant RESERVED_SUPPLY = 2000;
    uint256 public constant ICONIC_TOKEN_0_USD = 100000;

    // Phase boundaries over the global token id space (0..44999).
    uint256 public constant PHASE_0_END = 11250;
    uint256 public constant PHASE_1_END = 27000;
    uint256 public constant PHASE_2_END = 38250;
    uint256 public constant PHASE_3_END = 42750;
    uint256 public constant PHASE_4_END = 45000;

    // Gold index: prices are quoted in USD, then scaled by live gold / reference gold.
    uint256 public constant BASE_GOLD_REFERENCE_USD8 = 377500000000;

    // Full, unabbreviated EIP-55 checksummed wallets.
    address public walletOne = 0xB33c8E9024E4C965271248599D1632Fa345E5083;
    address public walletTwo = 0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf;

    // ---------------------------------------------------------------------
    // Network-scoped deployment state
    // ---------------------------------------------------------------------
    string public networkName;
    string public nativeGasCurrency;
    uint256 public recommendedDeployGasLimit;
    uint256 public chainStartTokenId;
    uint256 public chainEndTokenId;
    uint256 public maxSupply;

    /// @notice Informational mirror of how many tokens were minted on other chains.
    /// @dev Never used in pricing or id math: ids are globally unique by construction.
    uint256 public globalOffsetMinted = 0;

    uint256 public maxPerWallet = 20;
    bool public isMintActive = true;
    bool public autoForwardMintFunds = true;

    /// @notice Phase observed by the off-chain sync engine. Informational only.
    uint256 public globalSyncedPhase = 0;

    // ---------------------------------------------------------------------
    // Pricing oracles
    // ---------------------------------------------------------------------
    AggregatorV3Interface public goldUsdPriceFeed;
    AggregatorV3Interface public nativeUsdPriceFeed;
    bool public useLiveOracles = true;

    uint256 public syncedGoldPriceUSD8 = 377500000000;
    uint256 public fallbackNativePriceUSD8;

    uint256 public phase0Price;
    uint256 public phase1Price;
    uint256 public phase2Price;
    uint256 public phase3Price;
    uint256 public phase4Price;

    /// @notice USD targets of the five phases, 8 decimals: 1 / 20 / 60 / 120 / 1000.
    uint256[5] public phaseUSDValues = [uint256(1), 20, 60, 120, 1000];

    // ---------------------------------------------------------------------
    // Marketplace designation (stored as ranges; no unbounded loops)
    // ---------------------------------------------------------------------
    struct MarketplaceRange {
        uint256 fromTokenId;
        uint256 toTokenId;
        bool isMarketplace;
    }

    MarketplaceRange[] public marketplaceRanges;

    // ---------------------------------------------------------------------
    // Metadata
    // ---------------------------------------------------------------------
    bytes32 public immutable PROVENANCE_CIPHER_HASH;
    bytes32 public immutable REPOSITORY_ANCHOR_HASH;

    /// @notice Locked once by the owner; hash of the ordered concatenation of every token metadata hash.
    bytes32 public provenanceHash;

    string private _baseURIPrefix = "ipfs://Qmc4D5DT7TUhW8BCBauDbZcgy5w9BMKDq2HwMsCgYcxHhZ/";
    /// @dev Replace with a CID that resolves to a JSON document before deploying to production.
    string private contractMetadataURI = "ipfs://bafybeia7lqsnoljege47bied3htyizhe6cagjc5hgdv34yhvok26icbmi4";

    bool public revealed = false;
    string public unrevealedURI;

    // ---------------------------------------------------------------------
    // Reentrancy guard
    // ---------------------------------------------------------------------
    uint256 private _reentrancyStatus = 1;

    modifier nonReentrant() {
        require(_reentrancyStatus == 1, "Reentrant call");
        _reentrancyStatus = 2;
        _;
        _reentrancyStatus = 1;
    }

    // ---------------------------------------------------------------------
    // Events
    // ---------------------------------------------------------------------
    event MetadataUpdate(uint256 _tokenId);
    event BatchMetadataUpdate(uint256 _fromTokenId, uint256 _toTokenId);
    event MintingStatusChanged(bool isActive, uint256 timestamp);
    event OfficialProvenanceRegistered(
        address indexed creator,
        string legalName,
        string officialRepository,
        bytes32 provenanceHash,
        uint256 timestamp
    );
    event CrossChainSyncPulse(
        uint256 indexed chainId,
        uint256 chainMinted,
        uint256 globalEffectiveMinted,
        uint256 activePhase,
        uint256 currentNativePrice,
        uint256 currentUSDValuation,
        uint256 liveGoldPriceUSD8,
        uint256 timestamp
    );
    event GoldPriceSynchronized(uint256 indexed chainId, uint256 newGoldPriceUSD8, uint256 timestamp);
    event TokensAllocatedToWallet(
        address indexed recipient,
        uint256 fromTokenId,
        uint256 toTokenId,
        uint256 count
    );
    event MarketplaceRangeDesignated(uint256 fromTokenId, uint256 toTokenId, bool isMarketplace);
    event Revealed(uint256 timestamp);
    event ProvenanceHashLocked(bytes32 provenanceHash, uint256 timestamp);
    event MaxPerWalletUpdated(uint256 previousValue, uint256 newValue);

    constructor() ERC721A("AWSAN SULTAN ART", "ASA") Ownable(msg.sender) {
        PROVENANCE_CIPHER_HASH = keccak256(
            abi.encodePacked(
                CREATOR_LEGAL_NAME,
                OFFICIAL_REPOSITORY,
                _baseURIPrefix,
                contractMetadataURI,
                0xB33c8E9024E4C965271248599D1632Fa345E5083,
                0x8cc027434aDB59077202BA58D24EEeAd4Cf30ACf
            )
        );
        REPOSITORY_ANCHOR_HASH = keccak256(abi.encodePacked(OFFICIAL_REPOSITORY));

        _configureNetwork(block.chainid);

        // CRITICAL: ERC721A initialised _currentIndex from _startTokenId() before the range
        // was known, so the per-chain base must be applied explicitly before the first mint.
        _setStartIndex(chainStartTokenId);

        // Reserved supply: 1,000 to each official wallet, free, at deployment.
        // Note: these ids occupy the first 2,000 slots of this network's range, so they also
        // consume the cheapest phase slots of that range before any public mint.
        _mintERC2309(walletOne, 1000);
        _mintERC2309(walletTwo, 1000);

        emit OfficialProvenanceRegistered(
            msg.sender,
            CREATOR_LEGAL_NAME,
            OFFICIAL_REPOSITORY,
            PROVENANCE_CIPHER_HASH,
            block.timestamp
        );
        emit MintingStatusChanged(true, block.timestamp);
    }

    // ---------------------------------------------------------------------
    // Deployment configuration
    // ---------------------------------------------------------------------
    function _configureNetwork(uint256 cid) internal {
        recommendedDeployGasLimit = 1550000;

        if (cid == 8453) {
            networkName = "Base Mainnet";
            nativeGasCurrency = "ETH";
            chainStartTokenId = 0;
            chainEndTokenId = 5999;
            maxSupply = 6000;
            _setEthPrices();
            nativeUsdPriceFeed = AggregatorV3Interface(0x71041dddad3595F9CEd3DcCFBe3D1F4b0a16Bb70);
        } else if (cid == 56) {
            networkName = "BNB Smart Chain";
            nativeGasCurrency = "BNB";
            chainStartTokenId = 6000;
            chainEndTokenId = 11999;
            maxSupply = 6000;
            _setBnbPrices();
            goldUsdPriceFeed = AggregatorV3Interface(0x86896fEB19D8A607c3b11f2aF50A0f239Bd71CD0);
            nativeUsdPriceFeed = AggregatorV3Interface(0x0567F2323251f0Aab15c8dFb1967E4e8A7D42aeE);
        } else if (cid == 137) {
            networkName = "Polygon Mainnet";
            nativeGasCurrency = "POL";
            chainStartTokenId = 12000;
            chainEndTokenId = 16999;
            maxSupply = 5000;
            _setPolygonPrices();
            goldUsdPriceFeed = AggregatorV3Interface(0x0C466540B2ee1a31b441671eac0ca886e051E410);
            nativeUsdPriceFeed = AggregatorV3Interface(0xAB594600376Ec9fD91F8e885dADF0CE036862dE0);
        } else if (cid == 2026) {
            networkName = "AIDB Sovereign Chain";
            nativeGasCurrency = "AIDB";
            chainStartTokenId = 17000;
            chainEndTokenId = 21999;
            maxSupply = 5000;
            _setAidbPrices();
        } else if (cid == 4663) {
            networkName = "Robinhood Chain";
            nativeGasCurrency = "ETH";
            chainStartTokenId = 22000;
            chainEndTokenId = 25999;
            maxSupply = 4000;
            _setEthPrices();
        } else if (cid == 43114) {
            networkName = "Avalanche C-Chain";
            nativeGasCurrency = "AVAX";
            chainStartTokenId = 26000;
            chainEndTokenId = 28999;
            maxSupply = 3000;
            _setAvaxPrices();
            goldUsdPriceFeed = AggregatorV3Interface(0x1F41EF93DEce88747568098590d6551B703e42C2);
            nativeUsdPriceFeed = AggregatorV3Interface(0x0A77230d17318075983913bC2145DB16C7366156);
        } else if (cid == 1) {
            networkName = "Ethereum Mainnet";
            nativeGasCurrency = "ETH";
            chainStartTokenId = 29000;
            chainEndTokenId = 31999;
            maxSupply = 3000;
            _setEthPrices();
            goldUsdPriceFeed = AggregatorV3Interface(0x214eD9Da11D2fbe465a6fc601a91E62EbEc1a0D6);
            nativeUsdPriceFeed = AggregatorV3Interface(0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419);
        } else if (cid == 42161) {
            networkName = "Arbitrum One";
            nativeGasCurrency = "ETH";
            recommendedDeployGasLimit = 2100000;
            chainStartTokenId = 32000;
            chainEndTokenId = 34999;
            maxSupply = 3000;
            _setEthPrices();
            goldUsdPriceFeed = AggregatorV3Interface(0x1F954Dc24a49708C26E0C1777f16750B5C6d5a2c);
            nativeUsdPriceFeed = AggregatorV3Interface(0x639Fe6ab55C921f74e7fac1ee960C0B6293ba612);
        } else if (cid == 10) {
            networkName = "OP Mainnet";
            nativeGasCurrency = "ETH";
            chainStartTokenId = 35000;
            chainEndTokenId = 37999;
            maxSupply = 3000;
            _setEthPrices();
            nativeUsdPriceFeed = AggregatorV3Interface(0x13e3Ee699D1909E989722E753853AE30b17e08c5);
        } else if (cid == 59144) {
            networkName = "Linea Mainnet";
            nativeGasCurrency = "ETH";
            chainStartTokenId = 38000;
            chainEndTokenId = 40499;
            maxSupply = 2500;
            _setEthPrices();
        } else if (cid == 534352) {
            networkName = "Scroll Mainnet";
            nativeGasCurrency = "ETH";
            chainStartTokenId = 40500;
            chainEndTokenId = 42999;
            maxSupply = 2500;
            _setEthPrices();
        } else if (cid == 81457) {
            networkName = "Blast Mainnet";
            nativeGasCurrency = "ETH";
            chainStartTokenId = 43000;
            chainEndTokenId = 44999;
            maxSupply = 2000;
            _setEthPrices();
        } else {
            networkName = "Custom EVM Network";
            nativeGasCurrency = "ETH";
            chainStartTokenId = 0;
            chainEndTokenId = 2999;
            maxSupply = 3000;
            _setEthPrices();
        }
    }

    function _startTokenId() internal view virtual override returns (uint256) {
        return chainStartTokenId;
    }

    // ---------------------------------------------------------------------
    // Native fallback prices (used only when an oracle is unavailable)
    // ---------------------------------------------------------------------
    function _setEthPrices() internal {
        fallbackNativePriceUSD8 = 300000000000;
        phase0Price = 0.00033 ether;
        phase1Price = 0.0067 ether;
        phase2Price = 0.02 ether;
        phase3Price = 0.04 ether;
        phase4Price = 0.333 ether;
    }

    function _setBnbPrices() internal {
        fallbackNativePriceUSD8 = 60000000000;
        phase0Price = 0.0017 ether;
        phase1Price = 0.033 ether;
        phase2Price = 0.1 ether;
        phase3Price = 0.2 ether;
        phase4Price = 1.67 ether;
    }

    function _setPolygonPrices() internal {
        fallbackNativePriceUSD8 = 50000000;
        phase0Price = 2 ether;
        phase1Price = 40 ether;
        phase2Price = 120 ether;
        phase3Price = 240 ether;
        phase4Price = 2000 ether;
    }

    function _setAvaxPrices() internal {
        fallbackNativePriceUSD8 = 3000000000;
        phase0Price = 0.033 ether;
        phase1Price = 0.67 ether;
        phase2Price = 2 ether;
        phase3Price = 4 ether;
        phase4Price = 33.3 ether;
    }

    function _setAidbPrices() internal {
        fallbackNativePriceUSD8 = 100000000;
        phase0Price = 1 ether;
        phase1Price = 20 ether;
        phase2Price = 60 ether;
        phase3Price = 120 ether;
        phase4Price = 1000 ether;
    }

    // ---------------------------------------------------------------------
    // Oracles
    // ---------------------------------------------------------------------
    /// @dev Reads an 8-decimal USD answer from a Chainlink feed without ever reverting.
    ///      Handles: zero address, address without code, stale/negative answer, odd decimals.
    function _readUsdFeed(AggregatorV3Interface feed) internal view returns (uint256 value) {
        if (address(feed) == address(0) || address(feed).code.length == 0) return 0;
        try feed.latestRoundData() returns (uint80, int256 answer, uint256, uint256 updatedAt, uint80) {
            if (answer <= 0 || updatedAt == 0) return 0;
            try feed.decimals() returns (uint8 dec) {
                uint256 a = uint256(answer);
                if (dec == 8) return a;
                if (dec > 8) return a / (10 ** (dec - 8));
                return a * (10 ** (8 - dec));
            } catch {
                return 0;
            }
        } catch {
            return 0;
        }
    }

    function getLatestGoldPriceUSD8() public view returns (uint256) {
        if (useLiveOracles) {
            uint256 live = _readUsdFeed(goldUsdPriceFeed);
            if (live > 0) return live;
        }
        return syncedGoldPriceUSD8;
    }

    function getLatestNativePriceUSD8() public view returns (uint256) {
        if (useLiveOracles) {
            uint256 live = _readUsdFeed(nativeUsdPriceFeed);
            if (live > 0) return live;
        }
        return fallbackNativePriceUSD8;
    }

    // ---------------------------------------------------------------------
    // Phase and price math
    // ---------------------------------------------------------------------
    /// @notice Phase of a token id. The ladder is global: ids 0-11249 = phase 0, and so on
    ///         according to the per-network ranges reserved in the constructor.
    /// @dev Because ids are globally unique, a network whose range starts high begins at a
    ///      higher phase: Base/BSC open at phase 0, Polygon/AIDB/Robinhood at phase 1,
    ///      Avalanche/Ethereum/Arbitrum/OP at phase 2, Linea/Scroll at phase 3, Blast at 4.
    function getPhaseForGlobalTokenId(uint256 globalTokenId) public pure returns (uint256) {
        if (globalTokenId < PHASE_0_END) return 0;
        if (globalTokenId < PHASE_1_END) return 1;
        if (globalTokenId < PHASE_2_END) return 2;
        if (globalTokenId < PHASE_3_END) return 3;
        return 4;
    }

    function phaseEndId(uint256 phase) public pure returns (uint256) {
        if (phase == 0) return PHASE_0_END;
        if (phase == 1) return PHASE_1_END;
        if (phase == 2) return PHASE_2_END;
        if (phase == 3) return PHASE_3_END;
        return PHASE_4_END;
    }

    /// @notice Global id of the next token this contract will mint.
    function nextGlobalTokenId() public view returns (uint256) {
        return chainStartTokenId + _totalMinted();
    }

    function getGoldAdjustedPhaseUSD8(uint256 phase) public view returns (uint256) {
        require(phase <= 4, "Invalid phase");
        uint256 liveGold = getLatestGoldPriceUSD8();
        uint256 baseUsd8 = phaseUSDValues[phase] * 1e8;
        return (baseUsd8 * liveGold) / BASE_GOLD_REFERENCE_USD8;
    }

    function getGoldAdjustedPhaseNativePrice(uint256 phase) public view returns (uint256) {
        require(phase <= 4, "Invalid phase");
        uint256 adjustedUsd8 = getGoldAdjustedPhaseUSD8(phase);
        uint256 nativeUsd8 = getLatestNativePriceUSD8();
        if (nativeUsd8 > 0) {
            return (adjustedUsd8 * 1e18) / nativeUsd8;
        }
        uint256 liveGold = getLatestGoldPriceUSD8();
        uint256 baseNative = getBaseNativePrice(phase);
        return (baseNative * liveGold) / BASE_GOLD_REFERENCE_USD8;
    }

    function getBaseNativePrice(uint256 phase) public view returns (uint256) {
        if (phase == 0) return phase0Price;
        if (phase == 1) return phase1Price;
        if (phase == 2) return phase2Price;
        if (phase == 3) return phase3Price;
        return phase4Price;
    }

    function getCurrentPhase() public view returns (uint256) {
        return getPhaseForGlobalTokenId(nextGlobalTokenId());
    }

    function getCurrentMintPrice() public view returns (uint256) {
        return getGoldAdjustedPhaseNativePrice(getCurrentPhase());
    }

    /// @notice Exact cost of minting `quantity` tokens right now, including phase transitions.
    function quoteMint(uint256 quantity) public view returns (uint256 cost) {
        uint256 id = nextGlobalTokenId();
        uint256 remaining = quantity;
        while (remaining > 0) {
            uint256 phase = getPhaseForGlobalTokenId(id);
            uint256 segmentEnd = phaseEndId(phase);
            uint256 take = segmentEnd > id ? segmentEnd - id : 0;
            if (take == 0) break;
            if (take > remaining) take = remaining;
            cost += getGoldAdjustedPhaseNativePrice(phase) * take;
            id += take;
            remaining -= take;
        }
    }

    function getTokenDetailsAndPrice(uint256 tokenId)
        external
        view
        returns (
            bool existsOnChain,
            bool marketplaceDesignated,
            uint256 phase,
            uint256 goldAdjustedUsd8,
            uint256 nativePriceWei
        )
    {
        require(
            tokenId >= chainStartTokenId && tokenId <= chainEndTokenId,
            "Token ID outside this network range"
        );
        existsOnChain = _exists(tokenId);
        marketplaceDesignated = isMarketplaceToken(tokenId);
        phase = getPhaseForGlobalTokenId(tokenId);
        goldAdjustedUsd8 = getGoldAdjustedPhaseUSD8(phase);
        nativePriceWei = getGoldAdjustedPhaseNativePrice(phase);
    }

    // ---------------------------------------------------------------------
    // Minting
    // ---------------------------------------------------------------------
    function mint(uint256 quantity) external payable nonReentrant {
        require(isMintActive, "Minting is currently paused");
        require(quantity > 0 && quantity <= maxPerWallet, "Invalid quantity");
        require(balanceOf(msg.sender) + quantity <= maxPerWallet, "Exceeds max per wallet");
        require(_totalMinted() + quantity <= maxSupply, "Exceeds network max supply");

        uint256 totalCost = quoteMint(quantity);
        require(msg.value >= totalCost, "Insufficient funds sent");

        _mint(msg.sender, quantity);

        uint256 refund = msg.value - totalCost;
        if (refund > 0) {
            (bool refunded, ) = payable(msg.sender).call{value: refund}("");
            require(refunded, "Refund failed");
        }

        if (autoForwardMintFunds && totalCost > 0) {
            (bool forwarded, ) = payable(walletTwo).call{value: totalCost}("");
            require(forwarded, "Treasury transfer failed");
        }
    }

    function ownerMint(address to, uint256 quantity) external onlyOwner nonReentrant {
        require(to != address(0), "Invalid recipient");
        require(quantity > 0, "Invalid quantity");
        require(_totalMinted() + quantity <= maxSupply, "Exceeds network max supply");
        _mint(to, quantity);
        emit TokensAllocatedToWallet(to, nextGlobalTokenId() - quantity, nextGlobalTokenId() - 1, quantity);
    }

    function allocateRangeToWallet(
        address toWallet,
        uint256 fromTokenId,
        uint256 toTokenId
    ) external onlyOwner nonReentrant {
        require(toWallet != address(0), "Invalid recipient");
        require(fromTokenId >= chainStartTokenId && toTokenId <= chainEndTokenId, "Range outside chain bounds");
        require(toTokenId >= fromTokenId, "Invalid range order");
        require(fromTokenId == nextGlobalTokenId(), "Must allocate sequentially from next unminted ID");

        uint256 count = (toTokenId - fromTokenId) + 1;
        require(_totalMinted() + count <= maxSupply, "Exceeds network max supply");

        _mintERC2309(toWallet, count);
        emit TokensAllocatedToWallet(toWallet, fromTokenId, toTokenId, count);
    }

    function allocateSingleOrListToWallet(address toWallet, uint256[] calldata tokenIds)
        external
        onlyOwner
        nonReentrant
    {
        require(toWallet != address(0), "Invalid recipient");
        uint256 len = tokenIds.length;
        require(len > 0, "Empty token ID list");

        for (uint256 i = 0; i < len; i++) {
            uint256 targetId = tokenIds[i];
            require(targetId == nextGlobalTokenId(), "IDs must match sequential unminted order");
            require(_totalMinted() + 1 <= maxSupply, "Exceeds network max supply");
            _mint(toWallet, 1);
            emit TokensAllocatedToWallet(toWallet, targetId, targetId, 1);
        }
    }

    // ---------------------------------------------------------------------
    // Marketplace designation
    // ---------------------------------------------------------------------
    function designateMarketplaceRange(
        uint256 fromTokenId,
        uint256 toTokenId,
        bool _isMarketplace
    ) external onlyOwner {
        require(fromTokenId >= chainStartTokenId && toTokenId <= chainEndTokenId, "Range outside chain bounds");
        require(toTokenId >= fromTokenId, "Invalid range");
        marketplaceRanges.push(
            MarketplaceRange({fromTokenId: fromTokenId, toTokenId: toTokenId, isMarketplace: _isMarketplace})
        );
        emit MarketplaceRangeDesignated(fromTokenId, toTokenId, _isMarketplace);
    }

    function marketplaceRangeCount() external view returns (uint256) {
        return marketplaceRanges.length;
    }

    function clearMarketplaceRanges() external onlyOwner {
        delete marketplaceRanges;
    }

    /// @notice Last designation wins when ranges overlap.
    function isMarketplaceToken(uint256 tokenId) public view returns (bool) {
        uint256 len = marketplaceRanges.length;
        for (uint256 i = len; i > 0; i--) {
            MarketplaceRange storage r = marketplaceRanges[i - 1];
            if (tokenId >= r.fromTokenId && tokenId <= r.toTokenId) {
                return r.isMarketplace;
            }
        }
        return false;
    }

    // ---------------------------------------------------------------------
    // Price / oracle / state administration
    // ---------------------------------------------------------------------
    function syncLiveGoldPrice(uint256 _newGoldPriceUSD8) external onlyOwner {
        require(_newGoldPriceUSD8 > 0, "Invalid gold price");
        syncedGoldPriceUSD8 = _newGoldPriceUSD8;
        emit GoldPriceSynchronized(block.chainid, _newGoldPriceUSD8, block.timestamp);
        _emitBatchMetadataUpdate();
    }

    function setOracleFeeds(
        address _goldFeed,
        address _nativeFeed,
        uint256 _fallbackNativeUsd8,
        bool _useLiveOracles
    ) external onlyOwner {
        goldUsdPriceFeed = AggregatorV3Interface(_goldFeed);
        nativeUsdPriceFeed = AggregatorV3Interface(_nativeFeed);
        if (_fallbackNativeUsd8 > 0) {
            fallbackNativePriceUSD8 = _fallbackNativeUsd8;
        }
        useLiveOracles = _useLiveOracles;
    }

    /// @notice Records the phase observed by the sync engine. It does not change prices:
    ///         the price of a token is fixed by its own id, so no chain can drift.
    function syncGlobalPriceTier(uint256 _targetPhase, uint256 _liveGoldPriceUSD8) external onlyOwner {
        require(_targetPhase <= 4, "Invalid phase");
        globalSyncedPhase = _targetPhase;
        if (_liveGoldPriceUSD8 > 0) {
            syncedGoldPriceUSD8 = _liveGoldPriceUSD8;
            emit GoldPriceSynchronized(block.chainid, _liveGoldPriceUSD8, block.timestamp);
        }

        emit CrossChainSyncPulse(
            block.chainid,
            _totalMinted(),
            nextGlobalTokenId(),
            getCurrentPhase(),
            getCurrentMintPrice(),
            getGoldAdjustedPhaseUSD8(getCurrentPhase()),
            getLatestGoldPriceUSD8(),
            block.timestamp
        );

        _emitBatchMetadataUpdate();
    }

    function setGlobalOffsetMinted(uint256 _offset) external onlyOwner {
        globalOffsetMinted = _offset;
    }

    function toggleMintActive() external onlyOwner {
        isMintActive = !isMintActive;
        emit MintingStatusChanged(isMintActive, block.timestamp);
    }

    function setMintActive(bool _active) external onlyOwner {
        isMintActive = _active;
        emit MintingStatusChanged(_active, block.timestamp);
    }

    function setMaxPerWallet(uint256 _maxPerWallet) external onlyOwner {
        require(_maxPerWallet > 0, "Invalid limit");
        emit MaxPerWalletUpdated(maxPerWallet, _maxPerWallet);
        maxPerWallet = _maxPerWallet;
    }

    function updatePhasePrices(uint256 _p0, uint256 _p1, uint256 _p2, uint256 _p3, uint256 _p4)
        external
        onlyOwner
    {
        phase0Price = _p0;
        phase1Price = _p1;
        phase2Price = _p2;
        phase3Price = _p3;
        phase4Price = _p4;
    }

    function updatePhaseUSDValues(uint256 _p0, uint256 _p1, uint256 _p2, uint256 _p3, uint256 _p4)
        external
        onlyOwner
    {
        require(_p0 > 0 && _p1 > 0 && _p2 > 0 && _p3 > 0 && _p4 > 0, "Invalid USD value");
        phaseUSDValues = [_p0, _p1, _p2, _p3, _p4];
    }

    function setWallets(address _w1, address _w2) external onlyOwner {
        require(_w1 != address(0) && _w2 != address(0), "Invalid address");
        walletOne = _w1;
        walletTwo = _w2;
    }

    function setAutoForwardMintFunds(bool _status) external onlyOwner {
        autoForwardMintFunds = _status;
    }

    // ---------------------------------------------------------------------
    // Metadata
    // ---------------------------------------------------------------------
    function baseURI() public view returns (string memory) {
        return _baseURIPrefix;
    }

    function setBaseURI(string calldata _newBaseURI) external onlyOwner {
        _baseURIPrefix = _newBaseURI;
        _emitBatchMetadataUpdate();
    }

    function setContractURI(string calldata _newContractURI) external onlyOwner {
        contractMetadataURI = _newContractURI;
    }

    function contractURI() public view returns (string memory) {
        return contractMetadataURI;
    }

    function setUnrevealedURI(string calldata _uri) external onlyOwner {
        unrevealedURI = _uri;
    }

    function reveal() external onlyOwner {
        require(!revealed, "Already revealed");
        revealed = true;
        _emitBatchMetadataUpdate();
        emit Revealed(block.timestamp);
    }

    /// @notice One-shot commitment to the ordered provenance of the whole collection.
    function lockProvenanceHash(bytes32 _provenanceHash) external onlyOwner {
        require(provenanceHash == bytes32(0), "Already locked");
        require(_provenanceHash != bytes32(0), "Invalid hash");
        provenanceHash = _provenanceHash;
        emit ProvenanceHashLocked(_provenanceHash, block.timestamp);
    }

    function _baseURI() internal view virtual override returns (string memory) {
        return _baseURIPrefix;
    }

    function tokenURI(uint256 tokenId) public view virtual override returns (string memory) {
        require(_exists(tokenId), "URI query for nonexistent token");
        if (!revealed && bytes(unrevealedURI).length > 0) {
            return unrevealedURI;
        }
        return string(abi.encodePacked(_baseURIPrefix, tokenId.toString(), ".json"));
    }

    function _emitBatchMetadataUpdate() internal {
        if (_totalMinted() > 0) {
            emit BatchMetadataUpdate(chainStartTokenId, chainStartTokenId + _totalMinted() - 1);
        }
    }

    // ---------------------------------------------------------------------
    // Royalties (ERC-2981), valued in USD so every chain behaves identically
    // ---------------------------------------------------------------------
    function royaltyInfo(uint256, uint256 _salePrice) public view virtual override returns (address, uint256) {
        uint256 usd8 = (_salePrice * getLatestNativePriceUSD8()) / 1e18;
        uint96 feeBps;
        if (usd8 < 100e8) {
            feeBps = 500; // 5%
        } else if (usd8 < 1000e8) {
            feeBps = 350; // 3.5%
        } else if (usd8 < 10000e8) {
            feeBps = 200; // 2%
        } else {
            feeBps = 100; // 1%
        }
        return (walletOne, (_salePrice * feeBps) / 10000);
    }

    // ---------------------------------------------------------------------
    // Treasury
    // ---------------------------------------------------------------------
    function withdraw() external onlyOwner nonReentrant {
        uint256 balance = address(this).balance;
        require(balance > 0, "No funds to withdraw");
        (bool success, ) = payable(walletTwo).call{value: balance}("");
        require(success, "Withdrawal failed");
    }

    // ---------------------------------------------------------------------
    // Read helpers (portal / dashboards)
    // ---------------------------------------------------------------------
    function getChainDeploymentAndGasInfo()
        external
        view
        returns (
            string memory _networkName,
            uint256 _chainId,
            string memory _gasCurrency,
            uint256 _recommendedGasLimit,
            uint256 _startId,
            uint256 _endId,
            uint256 _liveGoldUSD8,
            uint256 _currentNativeMintPrice
        )
    {
        return (
            networkName,
            block.chainid,
            nativeGasCurrency,
            recommendedDeployGasLimit,
            chainStartTokenId,
            chainEndTokenId,
            getLatestGoldPriceUSD8(),
            getCurrentMintPrice()
        );
    }

    /// @return oneBalance, oneUsd8, twoBalance, twoUsd8, totalUsd8
    function getWalletsHoldingsValuation()
        external
        view
        returns (uint256, uint256, uint256, uint256, uint256)
    {
        uint256 oneBalance = balanceOf(walletOne);
        uint256 twoBalance = balanceOf(walletTwo);
        uint256 oneUsd8 = oneBalance * ICONIC_TOKEN_0_USD * 1e8;
        uint256 twoUsd8 = twoBalance * ICONIC_TOKEN_0_USD * 1e8;
        return (oneBalance, oneUsd8, twoBalance, twoUsd8, oneUsd8 + twoUsd8);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        virtual
        override(ERC721A, ERC2981)
        returns (bool)
    {
        return interfaceId == 0x49064906 || super.supportsInterface(interfaceId);
    }
}
