#!/usr/bin/env bash
GITLAB_URL="${GITLAB_URL:-http://localhost:8080}"
EXEC_CMD="${EXEC_CMD:-kubectl -n gitlab exec -i deploy/gitlab --}"
PROJECT_NAME="${PROJECT_NAME:-mon-premier-projet}"
VISIBILITY="${VISIBILITY:-public}"
TOKEN_NAME="${TOKEN_NAME:-automation}"
TOKEN="${TOKEN:-glpat-$(openssl rand -hex 10)}"   # 20 caractères après le préfixe
GL="$GITLAB_URL/api/v4"
 
api() { curl -sS -H "PRIVATE-TOKEN: $TOKEN" "$@"; }
 
# 1. Attendre que GitLab réponde (le 1er démarrage prend plusieurs minutes)
echo "==> Attente de GitLab sur $GITLAB_URL ..."
until [ "$(curl -s -o /dev/null -w '%{http_code}' "$GITLAB_URL/users/sign_in")" = "200" ]; do
  sleep 10
done
echo "    GitLab est prêt."
 
# 2. Créer (ou recréer) le token d'accès de root
echo "==> Création du token d'accès ..."
RUBY="
u = User.find_by_username('root')
u.personal_access_tokens.where(name: '$TOKEN_NAME').destroy_all
t = u.personal_access_tokens.create!(scopes: [:api], name: '$TOKEN_NAME', expires_at: 30.days.from_now)
t.set_token('$TOKEN')
t.save!
"
$EXEC_CMD gitlab-rails runner "$RUBY" >/dev/null
 
# 3. Autoriser la visibilité publique (désactiver la restriction éventuelle)
echo "==> Réglage des paramètres d'instance ..."
api -X PUT -H "Content-Type: application/json" "$GL/application/settings" \
  --data '{"restricted_visibility_levels": [], "signup_enabled": false}' >/dev/null
 
# 4. Créer le projet (ou le mettre à jour s'il existe déjà)
echo "==> Projet '$PROJECT_NAME' (visibilité : $VISIBILITY) ..."
code=$(curl -s -o /dev/null -w '%{http_code}' -H "PRIVATE-TOKEN: $TOKEN" \
  "$GL/projects/root%2F$PROJECT_NAME")
 
if [ "$code" = "200" ]; then
  api -X PUT "$GL/projects/root%2F$PROJECT_NAME" --data "visibility=$VISIBILITY" >/dev/null
else
  api -X POST "$GL/projects" \
    --data "name=$PROJECT_NAME&visibility=$VISIBILITY&initialize_with_readme=true" >/dev/null
fi
 
echo
echo "Terminé."
echo "  Projet : $GITLAB_URL/root/$PROJECT_NAME"
echo "  Token  : $TOKEN"
 