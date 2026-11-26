/// The error ladder (SPEC.md section 4).
library;

export 'contracts/error_entry.dart' show ErrorEntry;
export 'contracts/idempotent_answer.dart' show IdempotentAnswer;
export 'contracts/mountaya_exception.dart'
    show
        ApiException,
        AuthenticationException,
        BadRequestException,
        BillingException,
        ConfigurationException,
        ConflictException,
        ConnectionException,
        DataException,
        ForbiddenException,
        IdempotencyKeyInUseException,
        IdempotentAnswerUnavailableException,
        MethodNotAllowedException,
        MountayaException,
        NotFoundException,
        PayloadTooLargeException,
        PreconditionFailedException,
        RateLimitException,
        SelectionException,
        ServerException;
export 'contracts/named_exception.dart' show NamedException;
export 'rules/is_mountaya_exception.dart'
    show isApiException, isMountayaException;
