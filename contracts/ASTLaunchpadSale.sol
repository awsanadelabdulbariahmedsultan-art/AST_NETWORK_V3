// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

interface IERC20Min {
    function transfer(address to, uint256 value) external returns (bool);
    function transferFrom(address from, address to, uint256 value) external returns (bool);
}

contract ASTLaunchpadSale {
    address public owner;
    address public treasury;
    uint16 public feeBps = 100; // 1%
    uint16 public constant MAX_FEE_BPS = 500;
    bool private locked;

    struct Sale {
        address seller;
        address token;
        uint256 priceWeiPerToken;
        uint256 remaining;
        bool active;
    }

    uint256 public saleCount;
    mapping(uint256 => Sale) public sales;

    event SaleCreated(uint256 indexed id, address indexed seller, address indexed token, uint256 amount, uint256 priceWei);
    event TokensPurchased(uint256 indexed id, address indexed buyer, uint256 tokens, uint256 paidAst, uint256 feeAst);
    event SaleCancelled(uint256 indexed id, uint256 refunded);

    modifier onlyOwner() { require(msg.sender == owner, "NOT_OWNER"); _; }
    modifier nonReentrant() { require(!locked, "REENTRANT"); locked = true; _; locked = false; }

    constructor(address treasury_) {
        require(treasury_ != address(0), "ZERO_TREASURY");
        owner = msg.sender;
        treasury = treasury_;
    }

    function setFeeBps(uint16 newFeeBps) external onlyOwner {
        require(newFeeBps <= MAX_FEE_BPS, "FEE_TOO_HIGH");
        feeBps = newFeeBps;
    }

    function createSale(address token, uint256 priceWeiPerToken, uint256 totalTokens) external nonReentrant returns (uint256 id) {
        require(token != address(0) && priceWeiPerToken > 0 && totalTokens > 0, "INVALID_PARAMS");
        require(IERC20Min(token).transferFrom(msg.sender, address(this), totalTokens), "PULL_FAIL");
        id = ++saleCount;
        sales[id] = Sale(msg.sender, token, priceWeiPerToken, totalTokens, true);
        emit SaleCreated(id, msg.sender, token, totalTokens, priceWeiPerToken);
    }

    function buy(uint256 id) external payable nonReentrant {
        Sale storage s = sales[id];
        require(s.active && msg.value > 0, "SALE_INACTIVE");
        uint256 tokens = (msg.value * 1e18) / s.priceWeiPerToken;
        require(tokens > 0 && tokens <= s.remaining, "BAD_AMOUNT");
        s.remaining -= tokens;
        if (s.remaining == 0) s.active = false;

        uint256 fee = (msg.value * feeBps) / 10000;
        uint256 sellerAmt = msg.value - fee;

        if (fee > 0) {
            (bool fOk, ) = treasury.call{value: fee}("");
            require(fOk, "FEE_FAIL");
        }
        (bool sOk, ) = s.seller.call{value: sellerAmt}("");
        require(sOk, "SELLER_FAIL");
        require(IERC20Min(s.token).transfer(msg.sender, tokens), "SEND_FAIL");
        emit TokensPurchased(id, msg.sender, tokens, msg.value, fee);
    }

    function cancelSale(uint256 id) external nonReentrant {
        Sale storage s = sales[id];
        require(msg.sender == s.seller && s.active, "CANNOT_CANCEL");
        uint256 rem = s.remaining;
        s.remaining = 0;
        s.active = false;
        require(IERC20Min(s.token).transfer(s.seller, rem), "REFUND_FAIL");
        emit SaleCancelled(id, rem);
    }
}
