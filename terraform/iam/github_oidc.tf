resource "aws_iam_openid_connect_provider" "github" {
	url = "https://token.actions.githubusercontent.com"
	client_id_list = ["sts.amazonaws.com"]

}
# Add the Trust policy
data "aws_iam_policy_document" "github_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = ["repo:Ashut2@144626163/FinComm-prod-style-aws@1340451361:ref:refs/heads/main"]
    }
  }
}

resource "aws_iam_role" "github_ci" {
  name               = "fincomm-github-ci"
  assume_role_policy = data.aws_iam_policy_document.github_trust.json
}

#Add the permission policy 
data "aws_ecr_repository" "cart" {
  name = "fincomm/cart"
}

data "aws_iam_policy_document" "github_push" {
  statement {
    actions   = ["ecr:GetAuthorizationToken"]
    resources = ["*"]
  }

  statement {
    actions = [
      "ecr:BatchCheckLayerAvailability",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload",
      "ecr:PutImage",
    ]
    resources = [data.aws_ecr_repository.cart.arn]
  }
}

resource "aws_iam_role_policy" "github_push" {
  name   = "ecr-push-cart"
  role   = aws_iam_role.github_ci.id
  policy = data.aws_iam_policy_document.github_push.json
}

#output
output "github_ci_role_arn" {
  value = aws_iam_role.github_ci.arn
}
