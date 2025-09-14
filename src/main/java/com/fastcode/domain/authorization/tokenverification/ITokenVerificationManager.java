package com.fastcode.domain.authorization.tokenverification;

import com.fastcode.domain.model.TokenverificationEntity;

public interface ITokenVerificationManager {
    TokenverificationEntity save(TokenverificationEntity entity);

    void delete(TokenverificationEntity entity);

    TokenverificationEntity findByTokenAndType(String token, String tokenType);

    TokenverificationEntity findByUserIdAndType(Long userId, String tokenType);
}
