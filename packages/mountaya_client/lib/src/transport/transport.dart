/// The transport: the client, its calls by declaration, and the values a call takes and answers
/// (SPEC.md sections 3 and 4).
library;

export 'contracts/base_urls.dart' show BaseUrls;
export 'contracts/binary_response.dart' show BinaryResponse;
export 'contracts/operation_caller.dart'
    show JsonBody, MultipartBody, MultipartFile, PagedQuery, RequestBody;
export 'contracts/operation_declaration.dart'
    show
        ActingUser,
        CredentialDeclaration,
        DataOperation,
        OperationDeclaration,
        PaginationDeclaration,
        SuccessKind,
        Surface;
export 'contracts/request_options.dart' show RequestOptions;
export 'contracts/response.dart' show Response;
export 'contracts/response_report.dart' show ResponseReport;
export 'contracts/url.dart' show Url;
export 'engines/mountaya.dart' show Mountaya;
